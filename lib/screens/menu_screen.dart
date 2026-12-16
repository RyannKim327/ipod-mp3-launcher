import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../widgets/ipod_layout.dart';

/// A reusable iPod-style menu screen driven by a list of [MenuItem]s.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.title,
    required this.items,
    this.showBack = false,
  });

  final String title;
  final List<MenuItem> items;
  final bool showBack;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _selectedIndex = 0;

  void _rotate(int delta) {
    if (widget.items.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % widget.items.length;
      if (_selectedIndex < 0) _selectedIndex += widget.items.length;
    });
    _tick();
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) {
      SystemSound.play(SystemSoundType.click);
    }
    settings.triggerFeedback();
  }

  void _select() {
    if (widget.items.isEmpty) return;
    final item = widget.items[_selectedIndex];
    final builder = item.destinationBuilder;
    if (builder == null) {
      _tick();
      // Keep the layout static: show a short in-screen message instead of a
      // floating snackbar that shifts attention away from the device shell.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.label} — coming soon'),
          duration: const Duration(milliseconds: 900),
        ),
      );
      return;
    }
    _tick();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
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
    return IpodLayout(
      title: widget.title,
      items: widget.items,
      selectedIndex: _selectedIndex.clamp(0, widget.items.length - 1),
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _select,
    );
  }
}
