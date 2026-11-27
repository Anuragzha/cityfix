import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Single categorical segment passed to [CityFixDonutChart].
@immutable
class ChartSegment {
  const ChartSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

/// Single vertical bar entry passed to [CityFixBarChart].
@immutable
class BarChartEntry {
  const BarChartEntry({
    required this.label,
    required this.value,
    this.color = CityFixColors.primaryAccent,
  });

  final String label;
  final double value;
  final Color color;
}

/// Single point passed to [CityFixTrendChart].
@immutable
class TrendChartPoint {
  const TrendChartPoint({required this.label, required this.value});

  final String label;
  final double value;
}

/// Responsive `CustomPainter` donut chart that renders a clean `0` empty ring
/// when [segments] are empty or sum to zero.
class CityFixDonutChart extends StatelessWidget {
  const CityFixDonutChart({
    required this.segments,
    super.key,
    this.centerLabel = 'Total',
    this.size = 152,
    this.strokeWidth = 22,
    this.showLegend = true,
    this.showPercentages = true,
  });

  final List<ChartSegment> segments;
  final String centerLabel;
  final double size;
  final double strokeWidth;
  final bool showLegend;
  final bool showPercentages;

  static final NumberFormat _compactFormat = NumberFormat.compact();

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<double>(
      0,
      (sum, item) => sum + math.max(0, item.value),
    );
    final formattedTotal = total <= 0
        ? '0'
        : total >= 1000
        ? _compactFormat.format(total)
        : total.round().toString();

    final ring = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(
              segments: segments,
              total: total,
              strokeWidth: strokeWidth,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(strokeWidth + 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  formattedTotal,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.kpiValueCompact.copyWith(
                    fontSize: size < 130 ? 18 : 22,
                  ),
                ),
                Text(
                  centerLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (!showLegend || segments.isEmpty) {
      return Center(child: ring);
    }

    final legend = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: segments.map((segment) {
        final safeValue = math.max(0, segment.value);
        final pct = total > 0 ? ((safeValue / total) * 100).round() : 0;
        final trailing = showPercentages ? '$pct%' : '${safeValue.round()}';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: segment.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: CityFixSpacing.xs),
              Expanded(
                child: Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.bodySmall.copyWith(
                    color: CityFixColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: CityFixSpacing.xs),
              Text(
                trailing,
                style: CityFixTypography.numericLabel.copyWith(
                  color: CityFixColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < size + 148;
        if (stackVertically) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ring,
              const SizedBox(height: CityFixSpacing.md),
              legend,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            ring,
            const SizedBox(width: CityFixSpacing.lg),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.total,
    required this.strokeWidth,
  });

  final List<ChartSegment> segments;
  final double total;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(
      8.0,
      (math.min(size.width, size.height) - strokeWidth) / 2,
    );
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Base empty ring
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = CityFixColors.divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    const gapRadians = 0.025;
    final nonZero = segments.where((s) => s.value > 0).toList();
    final totalGap = nonZero.length > 1 ? gapRadians * nonZero.length : 0.0;
    final usableArc = math.max(0.1, math.pi * 2 - totalGap);

    for (final segment in nonZero) {
      final sweep = (segment.value / total) * usableArc;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = segment.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += sweep + (nonZero.length > 1 ? gapRadians : 0);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.segments != segments;
}

/// Clean `CustomPainter` vertical bar chart supporting empty/zero states.
class CityFixBarChart extends StatelessWidget {
  const CityFixBarChart({
    required this.entries,
    super.key,
    this.height = 180,
    this.emptyLabel = 'No activity recorded yet',
  });

  final List<BarChartEntry> entries;
  final double height;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final maxVal = entries.fold<double>(
      0,
      (prev, e) => math.max(prev, math.max(0, e.value)),
    );

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CustomPaint(
                  size: Size.infinite,
                  painter: _BarChartPainter(entries: entries, maxValue: maxVal),
                ),
                if (entries.isEmpty || maxVal <= 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: CityFixSpacing.xxs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: CityFixColors.secondaryBg,
                      borderRadius: CityFixRadii.badgeRadius,
                      border: Border.all(color: CityFixColors.border),
                    ),
                    child: Text(
                      emptyLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.labelSmall.copyWith(
                        color: CityFixColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (entries.isNotEmpty) ...<Widget>[
            const SizedBox(height: CityFixSpacing.xs),
            Row(
              children: entries.map((entry) {
                return Expanded(
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: CityFixTypography.labelSmall,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.entries, required this.maxValue});

  final List<BarChartEntry> entries;
  final double maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = CityFixColors.divider
      ..strokeWidth = 1;

    // 4 horizontal gridlines
    const rows = 4;
    for (var i = 0; i <= rows; i++) {
      final y = size.height * (i / rows);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (entries.isEmpty || maxValue <= 0) return;

    final slotW = size.width / entries.length;
    final barW = math.min(28.0, slotW * 0.54);

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final ratio = (math.max(0, entry.value) / maxValue).clamp(0.0, 1.0);
      final barH = ratio * (size.height - 8);
      if (barH <= 0) continue;

      final left = i * slotW + (slotW - barW) / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, size.height - barH, barW, barH),
        topLeft: const Radius.circular(CityFixRadii.xs),
        topRight: const Radius.circular(CityFixRadii.xs),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = entry.color
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.maxValue != maxValue || oldDelegate.entries != entries;
}

/// Clean `CustomPainter` trend line chart supporting empty/zero states.
class CityFixTrendChart extends StatelessWidget {
  const CityFixTrendChart({
    required this.points,
    super.key,
    this.height = 180,
    this.lineColor = CityFixColors.primaryAccent,
    this.emptyLabel = 'No trend data yet',
  });

  final List<TrendChartPoint> points;
  final double height;
  final Color lineColor;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final maxVal = points.fold<double>(
      0,
      (prev, p) => math.max(prev, math.max(0, p.value)),
    );

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CustomPaint(
                  size: Size.infinite,
                  painter: _TrendChartPainter(
                    points: points,
                    maxValue: maxVal,
                    lineColor: lineColor,
                  ),
                ),
                if (points.isEmpty || maxVal <= 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: CityFixSpacing.xxs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: CityFixColors.secondaryBg,
                      borderRadius: CityFixRadii.badgeRadius,
                      border: Border.all(color: CityFixColors.border),
                    ),
                    child: Text(
                      emptyLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.labelSmall.copyWith(
                        color: CityFixColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (points.isNotEmpty) ...<Widget>[
            const SizedBox(height: CityFixSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _buildAxisLabels(points),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildAxisLabels(List<TrendChartPoint> pts) {
    if (pts.length <= 6) {
      return pts
          .map(
            (p) => Flexible(
              child: Text(
                p.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.labelSmall,
              ),
            ),
          )
          .toList();
    }
    return <Widget>[
      Text(pts.first.label, style: CityFixTypography.labelSmall),
      Text(pts[pts.length ~/ 2].label, style: CityFixTypography.labelSmall),
      Text(pts.last.label, style: CityFixTypography.labelSmall),
    ];
  }
}

class _TrendChartPainter extends CustomPainter {
  const _TrendChartPainter({
    required this.points,
    required this.maxValue,
    required this.lineColor,
  });

  final List<TrendChartPoint> points;
  final double maxValue;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = CityFixColors.divider
      ..strokeWidth = 1;

    const rows = 4;
    for (var i = 0; i <= rows; i++) {
      final y = size.height * (i / rows);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.isEmpty || maxValue <= 0) return;

    final usableH = math.max(12.0, size.height - 14);
    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : (i / (points.length - 1)) * size.width;
      final ratio = (math.max(0, points[i].value) / maxValue).clamp(0.0, 1.0);
      final y = size.height - (ratio * usableH) - 4;
      coords.add(Offset(x, y));
    }

    if (coords.length > 1) {
      final areaPath = Path()..moveTo(coords.first.dx, size.height);
      final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (var i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].dx, coords[i].dy);
        areaPath.lineTo(coords[i].dx, coords[i].dy);
      }
      areaPath
        ..lineTo(coords.last.dx, size.height)
        ..close();

      canvas.drawPath(
        areaPath,
        Paint()
          ..color = lineColor.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    final dotFill = Paint()..color = lineColor;
    final dotRing = Paint()
      ..color = CityFixColors.cardBg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final pt in coords) {
      canvas.drawCircle(pt, 4, dotFill);
      canvas.drawCircle(pt, 4, dotRing);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.maxValue != maxValue ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.points != points;
}
