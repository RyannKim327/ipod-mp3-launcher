import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'music_service.dart';

class MusicLibrary extends ChangeNotifier {
  MusicLibrary._internal() {
    _player.playerStateStream.listen((_) => notifyListeners());
    _player.positionStream.listen((_) => notifyListeners());
    _player.durationStream.listen((_) => notifyListeners());
    _player.currentIndexStream.listen((_) => notifyListeners());
    _player.shuffleModeEnabledStream.listen((_) => notifyListeners());
    _player.loopModeStream.listen((_) => notifyListeners());
  }

  static final MusicLibrary instance = MusicLibrary._internal();

  factory MusicLibrary() => instance;

  final AudioPlayer _player = AudioPlayer();
  List<MusicTrack> _tracks = const [];
  bool _loading = false;
  String? _error;
  bool _permissionDenied = false;
  bool _sessionConfigured = false;

  List<MusicTrack> get tracks => _tracks;
  bool get loading => _loading;
  String? get error => _error;
  bool get permissionDenied => _permissionDenied;
  AudioPlayer get player => _player;

  MusicTrack? get currentTrack {
    final index = _player.currentIndex;
    if (index == null || index < 0 || index >= _tracks.length) return null;
    return _tracks[index];
  }

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  bool get isPlaying => _player.playing;
  bool get shuffleEnabled => _player.shuffleModeEnabled;
  LoopMode get loopMode => _player.loopMode;

  String get loopLabel {
    switch (_player.loopMode) {
      case LoopMode.off:
        return 'Repeat: Off';
      case LoopMode.all:
        return 'Repeat: All';
      case LoopMode.one:
        return 'Repeat: One';
    }
  }

  Future<void> _ensureSession() async {
    if (_sessionConfigured) return;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _sessionConfigured = true;
    } catch (_) {
      // Playback can still work without explicit session config on some devices.
    }
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    _permissionDenied = false;
    notifyListeners();
    try {
      final status = await MusicService.ensurePermission();
      final granted = status.name == 'granted' || status.name == 'limited';
      final permanentlyDenied = status.name == 'permanentlyDenied';
      if (!granted) {
        _tracks = const [];
        _loading = false;
        _permissionDenied = true;
        _error = permanentlyDenied
            ? 'Permission denied. Enable in Settings.'
            : 'Music permission needed.';
        notifyListeners();
        return;
      }
      final tracks = await MusicService.scanDeviceMusic();
      _tracks = tracks;
      _loading = false;
      if (tracks.isEmpty) {
        _error = 'No music found. Check permission.';
      }
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = 'Could not scan music.';
      notifyListeners();
    }
  }

  Future<void> _ensurePlaylist({int initialIndex = 0, bool shuffle = false}) async {
    await _ensureSession();
    if (_tracks.isEmpty) return;
    final needsRebuild = _player.audioSource == null || _player.sequence.length != _tracks.length;
    if (needsRebuild) {
      await _player.setAudioSources(
        [
          for (int i = 0; i < _tracks.length; i++)
            AudioSource.file(
              _tracks[i].path,
              tag: MediaItem(
                id: _tracks[i].path,
                album: 'RetroPod',
                title: _tracks[i].title,
                artist: _tracks[i].artist,
              ),
            ),
        ],
        initialIndex: initialIndex,
      );
    }
    await _player.setShuffleModeEnabled(shuffle);
    if (shuffle) {
      await _player.shuffle();
    }
  }

  Future<void> playTrackAt(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    try {
      await _ensurePlaylist(initialIndex: index, shuffle: _player.shuffleModeEnabled);
      if (_player.audioSource == null || _player.sequence.length != _tracks.length) {
        // _ensurePlaylist rebuilt; nothing else to do.
      } else if (_player.currentIndex != index) {
        await _player.seek(Duration.zero, index: index);
      }
      await _player.play();
      notifyListeners();
    } catch (e) {
      _error = 'Could not play track.';
      notifyListeners();
    }
  }

  /// Starts playback on a random track (used for global play).
  Future<void> playRandom() async {
    if (_tracks.isEmpty) {
      await refresh();
    }
    if (_tracks.isEmpty) return;
    final index = Random().nextInt(_tracks.length);
    try {
      await _ensurePlaylist(initialIndex: index, shuffle: true);
      // Jump to the chosen index in the shuffled/unshuffled source then play.
      await _player.seek(Duration.zero, index: index);
      await _player.play();
      notifyListeners();
    } catch (e) {
      _error = 'Could not play track.';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    try {
      if (_player.playing) {
        await _player.pause();
      } else {
        if (_player.audioSource == null) {
          // As requested: when play is pressed with no active source, start random.
          await playRandom();
          return;
        }
        await _player.play();
      }
      notifyListeners();
    } catch (e) {
      _error = 'Playback error.';
      notifyListeners();
    }
  }

  Future<void> next() async {
    try {
      if (_player.audioSource == null) {
        await playRandom();
        return;
      }
      if (_player.hasNext) {
        await _player.seekToNext();
      } else {
        await _player.seek(Duration.zero, index: 0);
      }
      await _player.play();
    } catch (_) {}
  }

  Future<void> previous() async {
    try {
      if (_player.audioSource == null) {
        await playRandom();
        return;
      }
      if (_player.position > const Duration(seconds: 3)) {
        await _player.seek(Duration.zero);
      } else if (_player.hasPrevious) {
        await _player.seekToPrevious();
      } else {
        await _player.seek(Duration.zero);
      }
      await _player.play();
    } catch (_) {}
  }

  Future<void> toggleShuffle() async {
    final enabled = !_player.shuffleModeEnabled;
    await _player.setShuffleModeEnabled(enabled);
    if (enabled) {
      await _player.shuffle();
    }
    notifyListeners();
  }

  Future<void> cycleLoopMode() async {
    final nextMode = switch (_player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await _player.setLoopMode(nextMode);
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

