import 'dart:math';

import 'package:flutter/material.dart';

import '../models/report.dart';
import '../ui/kit.dart';

/// Green when the day landed in the target window, a lighter green when
/// under, tomato when over: the same rule everywhere in the history and the
/// report.
Color adherenceColor(PlatePalette p, double cals, double goal) {
  if (cals <= 0) return p.sunken;
  if (Report.isOnGoal(cals, goal)) return p.fresh;
  if (cals > goal) return p.fat;
  return p.fresh.withValues(alpha: 0.45);
}

/// The line of the goal through a chart.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 1.5),
      painter: _DashPainter(color),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(min(x + 4, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
