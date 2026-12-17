import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import 'apps_screen.dart';
import 'ebook_screen.dart';
import 'menu_screen.dart';
import 'placeholder_screen.dart';
import 'music_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static List<MenuItem> _items(BuildContext context) {
    return [
      MenuItem(
        id: 'music',
        label: 'Music',
        icon: Icons.music_note,
        destinationBuilder: (_) => const MusicScreen(),
      ),
      MenuItem(
        id: 'ebook',
        label: 'Ebook',
        icon: Icons.menu_book,
        destinationBuilder: (_) => const EbookScreen(),
      ),
      MenuItem(
        id: 'browser',
        label: 'Browser',
        icon: Icons.public,
        destinationBuilder: (_) => const PlaceholderScreen(
          title: 'Browser',
          message: 'A lightweight browser, styled to match the launcher.\n\nComing in Phase 4.',
          icon: Icons.public,
        ),
      ),
      MenuItem(
        id: 'apps',
        label: 'All Apps',
        icon: Icons.apps,
        destinationBuilder: (_) => const AppsScreen(),
      ),
      MenuItem(
        id: 'settings',
        label: 'Settings',
        icon: Icons.settings,
        destinationBuilder: (_) => const SettingsScreen(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MenuScreen(title: 'iPod', items: _items(context), showBack: false);
  }
}
