import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';

/// The rectangular LCD-style screen showing a menu list.
class IpodScreen extends StatelessWidget {
  const IpodScreen({
    super.key,
    required this.palette,
    required this.title,
    required this.items,
    required this.selectedIndex,
    this.wallpaper,
    this.wallpaperOpacity = 0.0,
  });

  final AppPalette palette;
  final String title;
  final List<MenuItem> items;
  final int selectedIndex;
  final ImageProvider? wallpaper;
  final double wallpaperOpacity;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final onBg = readableTextFor(p.screenBackground);

    return Container(
      decoration: BoxDecoration(
        color: p.screenBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF3A3A36), width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (wallpaper != null)
            Positioned.fill(
              child: Opacity(
                opacity: wallpaperOpacity.clamp(0.0, 1.0),
                child: Image(
                  image: wallpaper!,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
          // Subtle LCD scanline overlay
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ScanlinePainter()),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(title: title, palette: p, textColor: onBg),
              Divider(
                height: 1,
                thickness: 1,
                color: onBg.withValues(alpha: 0.35),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'No items',
                          style: TextStyle(
                            color: onBg.withValues(alpha: 0.7),
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final selected = index == selectedIndex;
                          return _MenuRow(
                            label: item.label,
                            selected: selected,
                            palette: p,
                            baseTextColor: onBg,
                            hasChevron: item.destinationBuilder != null,
                          );
                        },
                      ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: onBg.withValues(alpha: 0.35),
              ),
              _StatusBar(palette: p, textColor: onBg),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.palette,
    required this.textColor,
  });

  final String title;
  final AppPalette palette;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: palette.screenBackground.withValues(alpha: 0.85),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.battery_full,
            size: 16,
            color: textColor.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.selected,
    required this.palette,
    required this.baseTextColor,
    required this.hasChevron,
  });

  final String label;
  final bool selected;
  final AppPalette palette;
  final Color baseTextColor;
  final bool hasChevron;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? palette.screenHighlight : Colors.transparent;
    final fg = selected ? palette.screenHighlightText : baseTextColor;

    return Container(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: fg,
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hasChevron) Icon(Icons.chevron_right, size: 16, color: fg),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.palette, required this.textColor});

  final AppPalette palette;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      color: palette.screenBackground.withValues(alpha: 0.85),
      child: Row(
        children: [
          Text(
            'MPOP',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.75),
              fontFamily: 'monospace',
              fontSize: 10,
            ),
          ),
          const Spacer(),
          _ClockText(
            style: TextStyle(
              color: textColor.withValues(alpha: 0.75),
              fontFamily: 'monospace',
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small widget that shows the current time and updates itself every minute.
class _ClockText extends StatefulWidget {
  const _ClockText({required this.style});

  final TextStyle style;

  @override
  State<_ClockText> createState() => _ClockTextState();
}

class _ClockTextState extends State<_ClockText> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      final current = DateTime.now();
      if (current.minute != _now.minute || current.hour != _now.hour) {
        if (mounted) {
          setState(() {
            _now = current;
          });
        }
      } else {
        _now = current;
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _format(BuildContext context) {
    final time = TimeOfDay.fromDateTime(_now);
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Text(_format(context), style: widget.style);
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
