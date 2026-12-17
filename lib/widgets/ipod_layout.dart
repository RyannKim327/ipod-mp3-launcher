import 'package:flutter/material.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../services/music_library.dart';
import 'click_wheel.dart';
import 'ipod_screen.dart';

/// Fixed iPod shell layout used by every screen:
/// - top: LCD screen
/// - bottom: click wheel
///
/// The proportions are locked so the device looks the same across screens
/// and is not affected by content height, errors, or permission prompts.
class IpodLayout extends StatelessWidget {
  const IpodLayout({
    super.key,
    required this.title,
    required this.items,
    required this.selectedIndex,
    required this.onRotate,
    required this.onSelect,
    required this.onMenu,
    this.onNext,
    this.onPrevious,
    this.onPlayPause,
    this.wallpaperOpacity,
  });

  final String title;
  final List<MenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onRotate;
  final VoidCallback? onSelect;
  final VoidCallback? onMenu;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onPlayPause;
  final double? wallpaperOpacity;

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final palette = settings.palette;
    final music = MusicLibrary.instance;

    // Global media controls: play/pause always controls music.
    // Next/prev default to music controls, but screens can override (e.g. ebook paging).
    void next() {
      (onNext ?? music.next).call();
    }

    void prev() {
      (onPrevious ?? music.previous).call();
    }

    void playPause() {
      music.togglePlayPause();
    }

    return Scaffold(
      backgroundColor: palette.deviceBody,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: IpodScreen(
                        palette: palette,
                        title: title,
                        items: items,
                        selectedIndex: selectedIndex,
                        wallpaperOpacity:
                            wallpaperOpacity ?? settings.wallpaperOpacity,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size =
                              constraints.maxWidth < constraints.maxHeight
                              ? constraints.maxWidth
                              : constraints.maxHeight;
                          return ClickWheel(
                            palette: palette,
                            size: size.clamp(200.0, 320.0),
                            onRotate: onRotate,
                            onSelect: onSelect,
                            onMenu: onMenu,
                            onNext: next,
                            onPrevious: prev,
                            onPlayPause: playPause,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
