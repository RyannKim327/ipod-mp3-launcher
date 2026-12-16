import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import 'menu_screen.dart';
import 'placeholder_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static List<MenuItem> _items(BuildContext context) {
    return [
      MenuItem(
        id: 'music',
        label: 'Music',
        icon: Icons.music_note,
        destinationBuilder: (_) => const PlaceholderScreen(
          title: 'Music',
          message: 'Your music library will live here.\n\nPlaylists, artists, albums, and Now Playing — coming in Phase 2.',
          icon: Icons.music_note,
        ),
      ),
      MenuItem(
        id: 'ebook',
        label: 'Ebook',
        icon: Icons.menu_book,
        destinationBuilder: (_) => const PlaceholderScreen(
          title: 'Ebook',
          message: 'A minimalist ebook reader for EPUB, PDF, and TXT.\n\nLess scrolling, more reading — coming in Phase 3.',
          icon: Icons.menu_book,
        ),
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
        destinationBuilder: (_) => const PlaceholderScreen(
          title: 'All Apps',
          message: 'Installed apps will appear here in a retro list.\n\nComing in Phase 4.',
          icon: Icons.apps,
        ),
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
