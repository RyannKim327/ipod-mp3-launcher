import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import '../widgets/ipod_layout.dart';

// Generic static route: no slide animation so the device shell appears static.
class _NoAnimationRoute<T> extends PageRouteBuilder<T> {
  _NoAnimationRoute({required Widget page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedIndex = 0;

  List<MenuItem> _buildItems(AppSettings settings) {
    final opacityPct = '${(settings.wallpaperOpacity * 100).round()}%';
    final sounds = settings.clickSounds ? 'On' : 'Off';
    final vibration = settings.vibrationLevel.label;
    final theme = settings.themePreset.label;
    return [
      MenuItem(id: 'theme', label: 'Theme              $theme'),
      MenuItem(
        id: 'wallpaper_opacity',
        label: 'Wallpaper overlay  $opacityPct',
      ),
      MenuItem(id: 'click_sounds', label: 'Click sounds       $sounds'),
      MenuItem(id: 'vibration', label: 'Vibration          $vibration'),
      const MenuItem(id: 'reset_theme', label: 'Reset theme'),
      const MenuItem(id: 'permissions', label: 'Permissions'),
      const MenuItem(id: 'about', label: 'About'),
    ];
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
    settings.triggerFeedback();
  }

  void _rotate(int delta) {
    final items = _buildItems(AppSettingsScope.of(context));
    if (items.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % items.length;
      if (_selectedIndex < 0) _selectedIndex += items.length;
    });
    _tick();
  }

  Future<void> _select() async {
    final settings = AppSettingsScope.of(context);
    final items = _buildItems(settings);
    if (items.isEmpty) return;
    final item = items[_selectedIndex];
    _tick();

    switch (item.id) {
      case 'theme':
        await Navigator.of(context)
            .push(_NoAnimationRoute<void>(page: const ThemeScreen()));
        break;
      case 'wallpaper_opacity':
        await Navigator.of(
          context,
        ).push(_NoAnimationRoute<void>(page: const WallpaperOpacityScreen()));
        break;
      case 'click_sounds':
        await settings.setClickSounds(!settings.clickSounds);
        break;
      case 'vibration':
        await settings.cycleVibrationLevel();
        settings.triggerFeedback();
        break;
      case 'reset_theme':
        await settings.resetPalette();
        if (mounted) {
          _showMessage('Theme reset to Retro');
        }
        break;
      case 'permissions':
        await Navigator.of(context)
            .push(_NoAnimationRoute<void>(page: const PermissionsScreen()));
        break;
      case 'about':
        await Navigator.of(context)
            .push(_NoAnimationRoute<void>(page: const AboutScreen()));
        break;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final items = _buildItems(settings);
    final safeIndex = items.isEmpty
        ? 0
        : _selectedIndex.clamp(0, items.length - 1);

    return IpodLayout(
      title: 'Settings',
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _select,
    );
  }
}

class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  int _selectedIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = AppSettingsScope.of(context);
    final idx = kThemePresets.indexWhere((p) => p.id == settings.themePresetId);
    if (idx >= 0 && _selectedIndex == 0) {
      _selectedIndex = idx;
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
    if (kThemePresets.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % kThemePresets.length;
      if (_selectedIndex < 0) _selectedIndex += kThemePresets.length;
    });
    _tick();
  }

  Future<void> _select() async {
    final settings = AppSettingsScope.of(context);
    final preset = kThemePresets[_selectedIndex];
    await settings.setThemePreset(preset.id);
    _tick();
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final items = [
      for (final preset in kThemePresets)
        MenuItem(
          id: preset.id,
          label:
              '${settings.themePresetId == preset.id ? '● ' : '  '}${preset.label}',
        ),
    ];
    final safeIndex = items.isEmpty
        ? 0
        : _selectedIndex.clamp(0, items.length - 1);

    return IpodLayout(
      title: 'Theme',
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _select,
    );
  }
}

class WallpaperOpacityScreen extends StatefulWidget {
  const WallpaperOpacityScreen({super.key});

  @override
  State<WallpaperOpacityScreen> createState() => _WallpaperOpacityScreenState();
}

class _WallpaperOpacityScreenState extends State<WallpaperOpacityScreen> {
  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
    settings.triggerFeedback();
  }

  Future<void> _adjust(int delta) async {
    final settings = AppSettingsScope.of(context);
    final next = (settings.wallpaperOpacity + (delta * 0.02)).clamp(0.0, 0.6);
    await settings.setWallpaperOpacity(next);
    _tick();
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final pct = (settings.wallpaperOpacity * 100).round();
    final items = [
      MenuItem(id: 'value', label: 'Opacity: $pct%'),
      const MenuItem(id: 'hint1', label: 'Scroll to adjust'),
      const MenuItem(id: 'hint2', label: 'MENU to go back'),
    ];

    return IpodLayout(
      title: 'Wallpaper Overlay',
      items: items,
      selectedIndex: 0,
      onRotate: _adjust,
      onSelect: _goBack,
      onMenu: _goBack,
      onNext: () => _adjust(1),
      onPrevious: () => _adjust(-1),
      onPlayPause: _goBack,
    );
  }
}

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoListScreen(
      title: 'Permissions',
      lines: [
        'Files & media',
        '  Asked when needed',
        'Notifications',
        '  Asked when needed',
        'Manage in Android Settings',
        'Never accessed without consent',
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoListScreen(
      title: 'About',
      lines: [
        'RetroPod Launcher',
        'Version 0.1.0',
        'A retro iPod-inspired launcher.',
        'Less scrolling, more living.',
        'Music. Reading. Focus.',
      ],
    );
  }
}

class _InfoListScreen extends StatefulWidget {
  const _InfoListScreen({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  State<_InfoListScreen> createState() => _InfoListScreenState();
}

class _InfoListScreenState extends State<_InfoListScreen> {
  int _selectedIndex = 0;

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
    settings.triggerFeedback();
  }

  void _rotate(int delta) {
    if (widget.lines.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % widget.lines.length;
      if (_selectedIndex < 0) _selectedIndex += widget.lines.length;
    });
    _tick();
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      for (int i = 0; i < widget.lines.length; i++)
        MenuItem(id: 'line_$i', label: widget.lines[i]),
    ];
    final safeIndex = items.isEmpty
        ? 0
        : _selectedIndex.clamp(0, items.length - 1);

    return IpodLayout(
      title: widget.title,
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _goBack,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _goBack,
    );
  }
}
