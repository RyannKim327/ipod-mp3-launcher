import 'package:flutter/services.dart';

class InstalledApp {
  const InstalledApp({required this.name, required this.packageName});

  final String name;
  final String packageName;
}

class AppLauncherService {
  static const MethodChannel _channel = MethodChannel('ph.mpop.ipodlauncher/apps');

  static Future<List<InstalledApp>> getInstalledApps() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
      final list = result ?? <dynamic>[];
      return list
          .whereType<Map>()
          .map((m) {
            final name = (m['name'] ?? '').toString();
            final pkg = (m['packageName'] ?? '').toString();
            return InstalledApp(name: name.isEmpty ? pkg : name, packageName: pkg);
          })
          .where((a) => a.packageName.isNotEmpty)
          .toList();
    } on PlatformException {
      return <InstalledApp>[];
    } catch (_) {
      return <InstalledApp>[];
    }
  }

  static Future<bool> launchApp(String packageName) async {
    try {
      final ok = await _channel.invokeMethod<bool>('launchApp', {'packageName': packageName});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
