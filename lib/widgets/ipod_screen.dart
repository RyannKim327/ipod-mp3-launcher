import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';

/// The rectangular LCD-style screen showing a menu list.
class IpodScreen extends StatefulWidget {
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
  State<IpodScreen> createState() => _IpodScreenState();
}

class _IpodScreenState extends State<IpodScreen> {
  final ScrollController _scrollController = ScrollController();

  static const double _itemExtent = 30.0;
  static const double _listPadding = 4.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureSelectedVisible());
  }

  @override
  void didUpdateWidget(covariant IpodScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.items.length != widget.items.length ||
        oldWidget.title != widget.title) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureSelectedVisible());
    }
  }

  void _ensureSelectedVisible() {
    if (!mounted || !_scrollController.hasClients) return;
    if (widget.items.isEmpty) return;

    final maxIndex = widget.items.length - 1;
    final index = widget.selectedIndex.clamp(0, maxIndex);
    final position = _scrollController.position;
    final viewport = position.viewportDimension;
    final maxScroll = position.maxScrollExtent;

    final itemTop = _listPadding + (index * _itemExtent);
    final itemBottom = itemTop + _itemExtent;

    // Keep a small lookahead so the next couple of items are visible when possible.
    final lookahead = _itemExtent * 2;
    final visibleTop = position.pixels;
    final visibleBottom = position.pixels + viewport;

    double target = position.pixels;
    if (itemTop < visibleTop + _listPadding) {
      // Scrolling up: keep selected near top.
      target = itemTop - _listPadding;
    } else if (itemBottom + lookahead > visibleBottom - _listPadding) {
      // Scrolling down: keep room for the next items below selection.
      target = itemBottom + lookahead - viewport + _listPadding;
      // But never scroll past the point needed to reveal the selected item itself.
      final minTargetForItem = itemBottom - viewport + _listPadding;
      if (target < minTargetForItem) target = minTargetForItem;
    } else {
      return;
    }

    _scrollController.jumpTo(target.clamp(0.0, maxScroll));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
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
          if (widget.wallpaper != null)
            Positioned.fill(
              child: Opacity(
                opacity: widget.wallpaperOpacity.clamp(0.0, 1.0),
                child: Image(
                  image: widget.wallpaper!,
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
              _Header(title: widget.title, palette: p, textColor: onBg),
              Divider(
                height: 1,
                thickness: 1,
                color: onBg.withValues(alpha: 0.35),
              ),
              Expanded(
                child: widget.items.isEmpty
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
                        controller: _scrollController,
                        // Navigation is click-wheel driven; keep the list from
                        // being dragged/swiped manually.
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: _listPadding),
                        itemExtent: _itemExtent,
                        itemCount: widget.items.length,
                        itemBuilder: (context, index) {
                          final item = widget.items[index];
                          final selected = index == widget.selectedIndex;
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
