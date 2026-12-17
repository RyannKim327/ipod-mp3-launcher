import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class EbookItem {
  const EbookItem({
    required this.path,
    required this.name,
    required this.extension,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final String extension;
  final int sizeBytes;

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class EbookService {
  static const supported = {'.epub', '.pdf', '.txt'};

  /// Preferred ebook folder: `<external-storage>/mpop/ipod/ebook`
  /// Falls back to app documents dir if external storage isn't available.
  static Future<Directory> ensureEbookDir() async {
    Directory? base;
    try {
      // Common Android external storage root.
      final ext = Directory('/storage/emulated/0');
      if (await ext.exists()) {
        base = ext;
      }
    } catch (_) {}
    base ??= await getApplicationDocumentsDirectory();

    final dir = Directory('${base.path}/mpop/ipod/ebook');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<PermissionStatus> ensureStoragePermission() async {
    final statuses = await <Permission>[
      Permission.storage,
      Permission.manageExternalStorage,
    ].request();
    final storage = statuses[Permission.storage] ?? PermissionStatus.denied;
    final manage = statuses[Permission.manageExternalStorage] ?? PermissionStatus.denied;
    if (storage.isGranted || manage.isGranted) {
      return PermissionStatus.granted;
    }
    // On newer Android, direct reads may still work in app-specific locations;
    // we still return the most relevant status for messaging.
    if (storage.isPermanentlyDenied || manage.isPermanentlyDenied) {
      return PermissionStatus.permanentlyDenied;
    }
    return storage;
  }

  static Future<List<EbookItem>> listEbooks() async {
    await ensureStoragePermission();
    final dir = await ensureEbookDir();
    if (!await dir.exists()) return <EbookItem>[];
    final items = <EbookItem>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final path = entity.path;
      final lower = path.toLowerCase();
      final ext = _ext(lower);
      if (!supported.contains(ext)) continue;
      final stat = await entity.stat();
      final name = path.split(Platform.pathSeparator).last;
      items.add(EbookItem(path: path, name: name, extension: ext, sizeBytes: stat.size));
    }
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  static Future<EbookItem?> importFile(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) return null;
    final lower = sourcePath.toLowerCase();
    final ext = _ext(lower);
    if (!supported.contains(ext)) return null;
    final dir = await ensureEbookDir();
    final name = sourcePath.split(Platform.pathSeparator).last;
    final target = File('${dir.path}/$name');
    final copied = await source.copy(target.path);
    final stat = await copied.stat();
    return EbookItem(path: copied.path, name: name, extension: ext, sizeBytes: stat.size);
  }

  static String _ext(String lowerPath) {
    final dot = lowerPath.lastIndexOf('.');
    if (dot < 0) return '';
    return lowerPath.substring(dot);
  }
}
