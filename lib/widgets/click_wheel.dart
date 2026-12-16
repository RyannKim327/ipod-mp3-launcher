import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A classic iPod-style click wheel.
///
/// Gestures:
/// - Drag around the ring to scroll (calls [onRotate] with +1 / -1 steps).
/// - Tap the center to select.
/// - Tap the top/bottom/left/right quadrants for menu/back/prev/next.
class ClickWheel extends StatefulWidget {
  const ClickWheel({
    super.key,
    required this.palette,
    this.size = 260,
    this.onRotate,
    this.onSelect,
    this.onMenu,
    this.onNext,
    this.onPrevious,
    this.onPlayPause,
  });

  final AppPalette palette;
  final double size;
  final ValueChanged<int>? onRotate; // +1 = clockwise/down, -1 = counter/up
  final VoidCallback? onSelect;
  final VoidCallback? onMenu;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onPlayPause;

  @override
  State<ClickWheel> createState() => _ClickWheelState();
}

class _ClickWheelState extends State<ClickWheel> {
  double? _lastAngle;
  double _accumulated = 0.0;

  // Radians of rotation required to trigger one step.
  static const double _stepThreshold = math.pi / 14; // ~12.8 degrees

  void _handlePanStart(DragStartDetails details) {
    _lastAngle = _angleAt(details.localPosition);
    _accumulated = 0.0;
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final angle = _angleAt(details.localPosition);
    final last = _lastAngle;
    if (last == null) {
      _lastAngle = angle;
      return;
    }
    var delta = angle - last;
    // Normalize to [-pi, pi] to handle the wrap-around.
    if (delta > math.pi) delta -= 2 * math.pi;
    if (delta < -math.pi) delta += 2 * math.pi;
    _accumulated += delta;
    _lastAngle = angle;

    while (_accumulated >= _stepThreshold) {
      widget.onRotate?.call(1);
      _accumulated -= _stepThreshold;
    }
    while (_accumulated <= -_stepThreshold) {
      widget.onRotate?.call(-1);
      _accumulated += _stepThreshold;
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    _lastAngle = null;
    _accumulated = 0.0;
  }

  double _angleAt(Offset local) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final d = local - center;
    return math.atan2(d.dy, d.dx);
  }

  void _handleTap(TapUpDetails details) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final d = details.localPosition - center;
    final r = d.distance;
    final outer = widget.size / 2;
    final inner = widget.size * 0.28;

    if (r <= inner) {
      widget.onSelect?.call();
      return;
    }
    if (r > outer) return;

    // Determine quadrant: top = menu, bottom = play/pause, left = prev, right = next.
    if (d.dy.abs() > d.dx.abs()) {
      if (d.dy < 0) {
        widget.onMenu?.call();
      } else {
        widget.onPlayPause?.call();
      }
    } else {
      if (d.dx < 0) {
        widget.onPrevious?.call();
      } else {
        widget.onNext?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final size = widget.size;
    final iconStyle = TextStyle(
      color: p.wheelIcon,
      fontSize: size * 0.07,
      fontWeight: FontWeight.w700,
      fontFamily: 'monospace',
      letterSpacing: 1.0,
    );

    return Semantics(
      label: 'Click wheel',
      child: GestureDetector(
        onPanStart: _handlePanStart,
        onPanUpdate: _handlePanUpdate,
        onPanEnd: _handlePanEnd,
        onTapUp: _handleTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.wheelOuter,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.6),
                blurRadius: 2,
                offset: const Offset(0, -1),
              ),
            ],
            border: Border.all(color: const Color(0xFFBDBDB8), width: 1.5),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // MENU label (top)
              Positioned(
                top: size * 0.11,
                child: Text('MENU', style: iconStyle),
              ),
              // Previous (left)
              Positioned(
                left: size * 0.11,
                child: Icon(
                  Icons.skip_previous,
                  color: p.wheelIcon,
                  size: size * 0.1,
                ),
              ),
              // Next (right)
              Positioned(
                right: size * 0.11,
                child: Icon(
                  Icons.skip_next,
                  color: p.wheelIcon,
                  size: size * 0.1,
                ),
              ),
              // Play/Pause (bottom)
              Positioned(
                bottom: size * 0.11,
                child: Icon(
                  Icons.play_arrow,
                  color: p.wheelIcon,
                  size: size * 0.1,
                ),
              ),
              // Center button
              Container(
                width: size * 0.38,
                height: size * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.wheelInner,
                  border: Border.all(
                    color: const Color(0xFFCFCFCA),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
