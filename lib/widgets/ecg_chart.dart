import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/ecg_models.dart';
import '../theme/app_theme.dart';

class EcgChart extends StatelessWidget {
  const EcgChart({
    super.key,
    required this.points,
    this.scrollable = false,
    this.height = 220,
  });

  final List<EcgPoint> points;
  final bool scrollable;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double chartWidth = scrollable ? math.max(points.length * 3.0, 640) : double.infinity;

    final Widget chart = SizedBox(
      width: chartWidth,
      height: height,
      child: CustomPaint(
        painter: _EcgChartPainter(points: points),
      ),
    );

    if (!scrollable) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: chart,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: chart,
      ),
    );
  }
}

class _EcgChartPainter extends CustomPainter {
  const _EcgChartPainter({required this.points});

  final List<EcgPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()..color = Colors.white;
    final Paint smallGridPaint = Paint()
      ..color = const Color(0xFFFCE0EA)
      ..strokeWidth = 1;
    final Paint majorGridPaint = Paint()
      ..color = const Color(0xFFF5B8CC)
      ..strokeWidth = 1.2;
    final Paint linePaint = Paint()
      ..color = AppTheme.blushStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
      backgroundPaint,
    );

    const double smallStep = 18;
    const double majorStep = smallStep * 5;

    for (double x = 0; x <= size.width; x += smallStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), smallGridPaint);
    }
    for (double y = 0; y <= size.height; y += smallStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), smallGridPaint);
    }
    for (double x = 0; x <= size.width; x += majorStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), majorGridPaint);
    }
    for (double y = 0; y <= size.height; y += majorStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), majorGridPaint);
    }

    if (points.length < 2) {
      return;
    }

    final Path path = Path();
    final double maxValue = 1.6;
    final double minValue = -0.6;
    final double usableRange = maxValue - minValue;

    for (int index = 0; index < points.length; index++) {
      final double dx = (index / (points.length - 1)) * size.width;
      final double normalized = (points[index].millivolts - minValue) / usableRange;
      final double dy = size.height - (normalized * size.height);

      if (index == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _EcgChartPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

