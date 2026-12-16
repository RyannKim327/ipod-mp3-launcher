import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../widgets/ipod_layout.dart';

/// Placeholder screens use the exact same shell as the rest of the launcher, so
/// the main layout never changes shape while features are still being built.
class PlaceholderScreen extends StatefulWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.hourglass_empty,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  State<PlaceholderScreen> createState() => _PlaceholderScreenState();
}

class _PlaceholderScreenState extends State<PlaceholderScreen> {
  int _selectedIndex = 0;

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
    settings.triggerFeedback();
  }

  void _rotate(int delta) {
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % 2;
      if (_selectedIndex < 0) _selectedIndex += 2;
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
    // Split the message into short lines so it fits the retro list style.
    final lines = <String>[
      widget.title,
      ...widget.message
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty),
      'MENU to go back',
    ];
    final items = [
      for (int i = 0; i < lines.length; i++)
        MenuItem(id: 'line_$i', label: lines[i]),
    ];

    return IpodLayout(
      title: widget.title,
      items: items,
      selectedIndex: _selectedIndex.clamp(0, items.length - 1),
      onRotate: _rotate,
      onSelect: _goBack,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _goBack,
    );
  }
}
