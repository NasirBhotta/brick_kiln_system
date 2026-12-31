import 'dart:math' as math;

import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:flutter/material.dart';

class BarTrendChart extends StatelessWidget {
  const BarTrendChart({
    super.key,
    required this.points,
    required this.color,
    this.height = 180,
  });

  final List<TrendPoint> points;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children:
            points.map((point) {
              final maxValue = points
                  .map((entry) => entry.value)
                  .reduce(math.max);
              final factor = maxValue == 0 ? 0.0 : point.value / maxValue;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        point.value.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        height: 28 + (110 * factor),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(point.label),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}

class LineTrendChart extends StatelessWidget {
  const LineTrendChart({
    super.key,
    required this.points,
    required this.color,
    this.height = 180,
  });

  final List<TrendPoint> points;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _LineChartPainter(points: points, color: color),
        child: Padding(
          padding: const EdgeInsets.only(top: 140),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: points.map((point) => Text(point.label)).toList(),
          ),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({required this.points, required this.color});

  final List<TrendPoint> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }

    final maxValue = points.map((entry) => entry.value).reduce(math.max);
    final minValue = points.map((entry) => entry.value).reduce(math.min);
    final usableHeight = size.height - 42;
    final stepX = points.length == 1 ? 0.0 : size.width / (points.length - 1);

    final path = Path();
    final fillPath = Path();

    for (var i = 0; i < points.length; i++) {
      final ratio =
          maxValue == minValue
              ? 0.5
              : (points[i].value - minValue) / (maxValue - minValue);
      final dx = stepX * i;
      final dy = usableHeight - (usableHeight * ratio) + 8;
      if (i == 0) {
        path.moveTo(dx, dy);
        fillPath.moveTo(dx, usableHeight + 10);
        fillPath.lineTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
        fillPath.lineTo(dx, dy);
      }
    }

    fillPath.lineTo(size.width, usableHeight + 10);
    fillPath.close();

    canvas.drawPath(fillPath, Paint()..color = color.withValues(alpha: 0.10));

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    for (var i = 0; i < points.length; i++) {
      final ratio =
          maxValue == minValue
              ? 0.5
              : (points[i].value - minValue) / (maxValue - minValue);
      final offset = Offset(
        stepX * i,
        usableHeight - (usableHeight * ratio) + 8,
      );
      canvas.drawCircle(offset, 4.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
