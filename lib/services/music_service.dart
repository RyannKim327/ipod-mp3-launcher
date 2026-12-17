import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class MusicTrack {
  const MusicTrack({
    required this.path,
    required this.title,
    required this.artist,
    this.uri,
  });

  final String path;
  final String title;
  final String artist;
  final String? uri;
}

class MusicService {
  static const MethodChannel _channel = MethodChannel('ph.mpop.ipodlauncher/apps');

  static const _audioExtensions = <String>{
    '.mp3',
    '.m4a',
    '.aac',
    '.wav',
    '.ogg',
    '.flac',
    '.opus',
    '.amr',
  };

  static Future<PermissionStatus> ensurePermission() async {
    // Android 13+ uses READ_MEDIA_AUDIO; older uses READ_EXTERNAL_STORAGE.
    final statuses = await [Permission.audio, Permission.storage].request();
    final audio = statuses[Permission.audio] ?? PermissionStatus.denied;
    final storage = statuses[Permission.storage] ?? PermissionStatus.denied;
    if (audio.isGranted || storage.isGranted) {
      return PermissionStatus.granted;
    }
    if (audio.isPermanentlyDenied || storage.isPermanentlyDenied) {
      return PermissionStatus.permanentlyDenied;
    }
    return audio.isDenied ? audio : storage;
  }

  static Future<List<MusicTrack>> scanDeviceMusic() async {
    final status = await ensurePermission();
    if (!status.isGranted) return <MusicTrack>[];

    // Prefer MediaStore (works reliably on Android, including scoped storage).
    final mediaTracks = await _scanMediaStore();
    if (mediaTracks.isNotEmpty) return mediaTracks;

    // Fallback: direct file scan for devices/locations where MediaStore is empty.
    return _scanFiles();
  }

  static Future<List<MusicTrack>> _scanMediaStore() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getAudioFiles');
      final list = result ?? <dynamic>[];
      final tracks = <MusicTrack>[];
      for (final item in list) {
        if (item is! Map) continue;
        final title = (item['title'] ?? '').toString().trim();
        final artist = (item['artist'] ?? '').toString().trim();
        final path = (item['path'] ?? '').toString().trim();
        final uri = (item['uri'] ?? '').toString().trim();
        final resolvedPath = path.isNotEmpty ? path : uri;
        if (resolvedPath.isEmpty) continue;
        tracks.add(
          MusicTrack(
            path: resolvedPath,
            uri: uri.isEmpty ? null : uri,
            title: title.isEmpty ? _titleFromPath(resolvedPath) : title,
            artist: artist.isEmpty ? 'Unknown Artist' : artist,
          ),
        );
      }
      tracks.sort((a, b) {
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        if (byTitle != 0) return byTitle;
        return a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
      });
      return tracks;
    } catch (_) {
      return <MusicTrack>[];
    }
  }

  static Future<List<MusicTrack>> _scanFiles() async {
    final roots = <Directory>[
      Directory('/storage/emulated/0/Music'),
      Directory('/storage/emulated/0/Download'),
      Directory('/storage/emulated/0/Downloads'),
      Directory('/storage/emulated/0'),
    ];

    final found = <String, MusicTrack>{};
    for (final root in roots) {
      if (!await root.exists()) continue;
      try {
        await for (final entity in root.list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;
          final path = entity.path;
          final lower = path.toLowerCase();
          if (!_audioExtensions.any((ext) => lower.endsWith(ext))) continue;
          if (found.containsKey(path)) continue;
          found[path] = _trackFromPath(path);
        }
      } catch (_) {
        // Ignore folders we can't read and keep scanning others.
      }
    }

    final list = found.values.toList()
      ..sort((a, b) {
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        if (byTitle != 0) return byTitle;
        return a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
      });
    return list;
  }

  static MusicTrack _trackFromPath(String path) {
    final base = _titleFromPath(path);
    // Common pattern: Artist - Title
    final parts = base.split(' - ');
    if (parts.length >= 2) {
      final artist = parts.first.trim();
      final title = parts.sublist(1).join(' - ').trim();
      return MusicTrack(
        path: path,
        title: title.isEmpty ? base : title,
        artist: artist.isEmpty ? 'Unknown Artist' : artist,
      );
    }
    return MusicTrack(path: path, title: base, artist: 'Unknown Artist');
  }

  static String _titleFromPath(String path) {
    final fileName = path.split(Platform.pathSeparator).last;
    final dot = fileName.lastIndexOf('.');
    final base = dot > 0 ? fileName.substring(0, dot) : fileName;
    return base.trim().isEmpty ? fileName : base.trim();
  }
}
