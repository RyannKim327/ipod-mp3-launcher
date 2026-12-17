import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../services/app_launcher_service.dart';
import '../widgets/ipod_layout.dart';

class AppsScreen extends StatefulWidget {
  const AppsScreen({super.key});

  @override
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  List<InstalledApp> _apps = const [];
  bool _loading = true;
  String? _error;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final apps = await AppLauncherService.getInstalledApps();
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _loading = false;
        _selectedIndex = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load apps';
        _loading = false;
      });
    }
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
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
    if (_loading) return 1;
    if (_error != null) return 2; // error + retry
    if (_apps.isEmpty) return 2; // empty + refresh
    return _apps.length;
  }

  List<MenuItem> _buildItems() {
    if (_loading) {
      return const [MenuItem(id: 'loading', label: 'Loading apps...')];
    }
    if (_error != null) {
      return [
        MenuItem(id: 'error', label: _error!),
        const MenuItem(id: 'retry', label: 'Retry'),
      ];
    }
    if (_apps.isEmpty) {
      return const [
        MenuItem(id: 'empty', label: 'No apps found'),
        MenuItem(id: 'refresh', label: 'Refresh'),
      ];
    }
    return [
      for (final app in _apps) MenuItem(id: app.packageName, label: app.name),
    ];
  }

  Future<void> _select() async {
    if (_loading) return;
    _tick();
    if (_error != null) {
      if (_selectedIndex == 1) await _load();
      return;
    }
    if (_apps.isEmpty) {
      if (_selectedIndex == 1) await _load();
      return;
    }
    final app = _apps[_selectedIndex.clamp(0, _apps.length - 1)];
    final ok = await AppLauncherService.launchApp(app.packageName);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${app.name}')),
      );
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
      title: 'All Apps',
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
    );
  }
}
