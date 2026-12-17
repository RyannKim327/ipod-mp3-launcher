import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../services/music_library.dart';
import '../widgets/ipod_layout.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  late final MusicLibrary _library;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _library = MusicLibrary(); // singleton
    _library.addListener(_onLibChange);
    // Refresh only when we don't already have a loaded library.
    if (_library.tracks.isEmpty && !_library.loading) {
      _library.refresh();
    }
  }

  void _onLibChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _library.removeListener(_onLibChange);
    // Do not dispose: library is a shared singleton so playback can continue.
    super.dispose();
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  void _rotate(int delta) {
    final count = _itemCount();
    if (count <= 0) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % count;
      if (_selectedIndex < 0) _selectedIndex += count;
    });
    _tick();
  }

  int _itemCount() {
    // first item: Now Playing / status; rest: tracks
    return 1 + (_library.tracks.isEmpty ? 1 : _library.tracks.length);
  }

  List<MenuItem> _buildItems() {
    final items = <MenuItem>[];
    final current = _library.currentTrack;
    final playing = _library.isPlaying;
    if (_library.loading) {
      items.add(const MenuItem(id: 'status', label: 'Loading music...'));
    } else if (current != null) {
      items.add(MenuItem(
        id: 'nowplaying',
        label: '${playing ? '▶ ' : 'II '}${current.title}',
      ));
    } else {
      items.add(const MenuItem(id: 'nowplaying', label: 'Now Playing'));
    }

    if (_library.tracks.isEmpty && !_library.loading) {
      items.add(MenuItem(
        id: 'empty',
        label: _library.error ?? 'No songs found',
      ));
      items.add(const MenuItem(id: 'refresh', label: 'Refresh / scan again'));
      items.add(const MenuItem(id: 'hint', label: 'Allow music permission'));
    } else {
      for (int i = 0; i < _library.tracks.length; i++) {
        final t = _library.tracks[i];
        final isCurrent = _library.player.currentIndex == i;
        items.add(MenuItem(
          id: 'track_$i',
          label: '${isCurrent ? (playing ? '♪ ' : '• ') : ''}${t.title}',
        ));
      }
    }
    return items;
  }

  Future<void> _select() async {
    if (_library.loading) return;
    _tick();
    final items = _buildItems();
    if (items.isEmpty) return;
    final idx = _selectedIndex.clamp(0, items.length - 1);

    if (idx == 0) {
      // Now Playing / status row
      if (_library.currentTrack != null) {
        await Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                NowPlayingScreen(library: _library),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      } else {
        await _library.refresh();
      }
      return;
    }

    if (_library.tracks.isEmpty) {
      // Empty-state actions: refresh / permission hint
      await _library.refresh();
      return;
    }

    final trackIndex = idx - 1;
    if (trackIndex >= 0 && trackIndex < _library.tracks.length) {
      await _library.playTrackAt(trackIndex);
      if (mounted) {
        await Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                NowPlayingScreen(library: _library),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      }
    }
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildItems();
    final safeIndex = items.isEmpty ? 0 : _selectedIndex.clamp(0, items.length - 1);
    return IpodLayout(
      title: 'Music',
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
      onNext: () {
        _tick();
        _library.next();
      },
      onPrevious: () {
        _tick();
        _library.previous();
      },
      onPlayPause: () {
        _tick();
        _library.togglePlayPause();
      },
    );
  }
}

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key, required this.library});

  final MusicLibrary library;

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.library.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.library.removeListener(_onChange);
    super.dispose();
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  List<MenuItem> _items(MusicLibrary lib) {
    final track = lib.currentTrack;
    final pos = lib.player.position;
    final dur = lib.player.duration ?? Duration.zero;
    final playing = lib.isPlaying;
    final state = lib.player.playerState;
    final status = _statusText(state, playing);

    return <MenuItem>[
      MenuItem(id: 'title', label: track?.title ?? 'No track'),
      MenuItem(id: 'artist', label: track?.artist ?? 'Unknown Artist'),
      MenuItem(id: 'status', label: '$status  ${_fmt(pos)}/${_fmt(dur)}'),
      MenuItem(id: 'playpause', label: playing ? 'Pause' : 'Play'),
      const MenuItem(id: 'next', label: 'Next track'),
      const MenuItem(id: 'prev', label: 'Previous track'),
      MenuItem(id: 'shuffle', label: 'Shuffle: ${lib.shuffleEnabled ? 'On' : 'Off'}'),
      MenuItem(id: 'repeat', label: lib.loopLabel),
    ];
  }

  Future<void> _activate(MusicLibrary lib, String id) async {
    switch (id) {
      case 'playpause':
        await lib.togglePlayPause();
        break;
      case 'next':
        await lib.next();
        break;
      case 'prev':
        await lib.previous();
        break;
      case 'shuffle':
        await lib.toggleShuffle();
        break;
      case 'repeat':
        await lib.cycleLoopMode();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lib = widget.library;
    final items = _items(lib);
    final safeIndex = _selectedIndex.clamp(0, items.length - 1);

    return IpodLayout(
      title: 'Now Playing',
      items: items,
      selectedIndex: safeIndex,
      onRotate: (d) {
        setState(() {
          _selectedIndex = (_selectedIndex + d) % items.length;
          if (_selectedIndex < 0) _selectedIndex += items.length;
        });
        _tick();
      },
      onSelect: () async {
        _tick();
        await _activate(lib, items[safeIndex].id);
      },
      onMenu: () {
        _tick();
        Navigator.of(context).maybePop();
      },
      onNext: () async {
        _tick();
        await lib.next();
      },
      onPrevious: () async {
        _tick();
        await lib.previous();
      },
      onPlayPause: () async {
        _tick();
        await lib.togglePlayPause();
      },
    );
  }

  String _statusText(PlayerState state, bool playing) {
    if (state.processingState == ProcessingState.loading ||
        state.processingState == ProcessingState.buffering) {
      return 'Loading...';
    }
    if (state.processingState == ProcessingState.completed) {
      return 'Completed';
    }
    return playing ? 'Playing' : 'Paused';
  }
}
