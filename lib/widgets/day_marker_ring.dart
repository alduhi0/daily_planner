import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Draws small dots evenly distributed in a ring around the centre of the cell,
/// so a day can show many more markers than a single row of dots would allow.
class DayMarkerRing extends StatelessWidget {
  final List<Color> colors;
  const DayMarkerRing({super.key, required this.colors});

  /// Beyond this the dots become visually indistinguishable.
  static const maxDots = 12;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _RingPainter(colors.take(maxDots).toList()),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final List<Color> colors;
  const _RingPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    const dotRadius = 2.0;
    // Sit just outside the day-number circle, inset enough to stay in the cell.
    final ringRadius = math.min(size.width, size.height) / 2 - dotRadius - 1.5;
    if (ringRadius <= 0) return;

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < colors.length; i++) {
      // Start at the top and go clockwise.
      final angle = -math.pi / 2 + (2 * math.pi * i / colors.length);
      final offset = Offset(
        center.dx + ringRadius * math.cos(angle),
        center.dy + ringRadius * math.sin(angle),
      );
      canvas.drawCircle(offset, dotRadius, paint..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      !listEquals(oldDelegate.colors, colors);
}
