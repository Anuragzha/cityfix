import 'package:flutter/material.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Dignified 3-band Indian governance top strip (Saffron / White / India Green).
class CityFixTricolourStrip extends StatelessWidget {
  const CityFixTricolourStrip({super.key, this.height = 3.0});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: const Row(
        children: <Widget>[
          Expanded(child: ColoredBox(color: CityFixColors.saffronAccent)),
          Expanded(child: ColoredBox(color: Color(0xFFFFFFFF))),
          Expanded(child: ColoredBox(color: CityFixColors.indiaGreen)),
        ],
      ),
    );
  }
}

/// Authoritative CityFix civic governance emblem rendered in pure vector.
///
/// Depicts a Sovereign Navy governance seal enclosing a domed municipal
/// building, precision location pin, and lower Indian tricolour band.
class CityFixLogoMark extends StatelessWidget {
  const CityFixLogoMark({
    super.key,
    this.size = 48,
    this.pinColor = CityFixColors.govNavyHeader,
    this.innerColor = CityFixColors.cardBg,
  });

  final double size;
  final Color pinColor;
  final Color innerColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CityFixEmblemPainter(
          sealColor: pinColor,
          innerColor: innerColor,
        ),
      ),
    );
  }
}

class _CityFixEmblemPainter extends CustomPainter {
  const _CityFixEmblemPainter({
    required this.sealColor,
    required this.innerColor,
  });

  final Color sealColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final center = Offset(cx, cy);

    // Outer sovereign badge background
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: s, height: s),
      Radius.circular(s * 0.22),
    );
    canvas.drawRRect(
      outerRect,
      Paint()
        ..color = sealColor
        ..style = PaintingStyle.fill,
    );

    // Crisp outer governance ring
    final ringRadius = s * 0.39;
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.055,
    );

    // Inner circular white field
    final fieldRadius = s * 0.335;
    canvas.drawCircle(
      center,
      fieldRadius,
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.fill,
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: fieldRadius)),
    );

    // Lower Indian tricolour civic crescent band
    final bandTop = cy + fieldRadius * 0.42;
    final bandHeight = (fieldRadius * 0.58) / 3.0;
    canvas.drawRect(
      Rect.fromLTWH(cx - fieldRadius, bandTop, fieldRadius * 2, bandHeight),
      Paint()..color = CityFixColors.saffronAccent,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        cx - fieldRadius,
        bandTop + bandHeight,
        fieldRadius * 2,
        bandHeight,
      ),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        cx - fieldRadius,
        bandTop + bandHeight * 2,
        fieldRadius * 2,
        bandHeight + 2,
      ),
      Paint()..color = CityFixColors.indiaGreen,
    );

    // Architectural secretariat wings flanking the pin
    final civicPaint = Paint()
      ..color = sealColor
      ..style = PaintingStyle.fill;
    final wingY = cy + fieldRadius * 0.04;
    final wingBottom = bandTop;
    canvas.drawRect(
      Rect.fromLTRB(
        cx - fieldRadius * 0.84,
        wingY,
        cx - fieldRadius * 0.34,
        wingBottom,
      ),
      civicPaint,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        cx + fieldRadius * 0.34,
        wingY,
        cx + fieldRadius * 0.84,
        wingBottom,
      ),
      civicPaint,
    );

    // White vertical column cutouts on wings
    final colPaint = Paint()..color = innerColor;
    for (final xFrac in const <double>[-0.72, -0.58, 0.52, 0.66]) {
      canvas.drawRect(
        Rect.fromLTWH(
          cx + fieldRadius * xFrac,
          wingY + fieldRadius * 0.08,
          fieldRadius * 0.06,
          (wingBottom - wingY) * 0.72,
        ),
        colPaint,
      );
    }

    // Central precision map pin framing the municipal dome
    final pinCy = cy - fieldRadius * 0.14;
    final pinR = fieldRadius * 0.42;
    final pinTipY = cy + fieldRadius * 0.56;
    final pinPath = Path()
      ..moveTo(cx, pinTipY)
      ..cubicTo(
        cx - pinR * 0.42,
        pinTipY - pinR * 0.55,
        cx - pinR,
        pinCy + pinR * 0.52,
        cx - pinR,
        pinCy,
      )
      ..arcToPoint(
        Offset(cx + pinR, pinCy),
        radius: Radius.circular(pinR),
        clockwise: true,
      )
      ..cubicTo(
        cx + pinR,
        pinCy + pinR * 0.52,
        cx + pinR * 0.42,
        pinTipY - pinR * 0.55,
        cx,
        pinTipY,
      )
      ..close();

    canvas.drawPath(
      pinPath,
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.032,
    );
    canvas.drawPath(pinPath, civicPaint);

    // Crisp white inner circle inside pin + sovereign dome icon
    final domeR = pinR * 0.68;
    canvas.drawCircle(Offset(cx, pinCy), domeR, Paint()..color = innerColor);

    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: Offset(cx, pinCy), radius: domeR)),
    );
    // Dome cupola & base inside pin
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(cx, pinCy - domeR * 0.06),
        radius: domeR * 0.44,
      ),
      3.14159,
      3.14159,
      true,
      civicPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        cx - s * 0.012,
        pinCy - domeR * 0.66,
        s * 0.024,
        domeR * 0.22,
      ),
      civicPaint,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        cx - domeR * 0.68,
        pinCy - domeR * 0.04,
        cx + domeR * 0.68,
        pinCy + domeR * 0.92,
      ),
      civicPaint,
    );
    // Crisp colonnade arch cutout
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
          cx - domeR * 0.14,
          pinCy + domeR * 0.26,
          domeR * 0.28,
          domeR * 0.68,
        ),
        topLeft: Radius.circular(domeR * 0.14),
        topRight: Radius.circular(domeR * 0.14),
      ),
      Paint()..color = innerColor,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CityFixEmblemPainter oldDelegate) =>
      oldDelegate.sealColor != sealColor ||
      oldDelegate.innerColor != innerColor;
}

/// Institutional brand header pairing [CityFixLogoMark] with `CityFix` typography.
class CityFixBrandHeader extends StatelessWidget {
  const CityFixBrandHeader({
    super.key,
    this.direction = Axis.horizontal,
    this.logoSize = 36,
    this.wordmarkFontSize,
    this.tagline = 'Civic Grievance & Urban Portal',
    this.showTagline = true,
    this.onDark = false,
  });

  final Axis direction;
  final double logoSize;
  final double? wordmarkFontSize;
  final String? tagline;
  final bool showTagline;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final effectiveSize =
        wordmarkFontSize ?? (direction == Axis.vertical ? 28.0 : 20.0);
    final primaryWordColor = onDark
        ? const Color(0xFFFFFFFF)
        : CityFixColors.govNavyHeader;
    final secondaryWordColor = onDark
        ? const Color(0xFF93C5FD)
        : CityFixColors.secondaryAccent;
    final subtitleColor = onDark
        ? const Color(0xFFCBD5E1)
        : CityFixColors.textSecondary;

    final wordmark = RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: CityFixTypography.displaySmall.copyWith(
          fontSize: effectiveSize,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        children: <InlineSpan>[
          TextSpan(
            text: 'City',
            style: TextStyle(color: primaryWordColor),
          ),
          TextSpan(
            text: 'Fix',
            style: TextStyle(color: secondaryWordColor),
          ),
        ],
      ),
    );

    final taglineWidget =
        showTagline && tagline != null && tagline!.trim().isNotEmpty
        ? Text(
            tagline!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.bodySmall.copyWith(
              color: subtitleColor,
              fontSize: direction == Axis.vertical ? 12.5 : 10.5,
              fontWeight: FontWeight.w500,
            ),
          )
        : null;

    if (direction == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CityFixLogoMark(size: logoSize),
          const SizedBox(height: CityFixSpacing.sm),
          wordmark,
          if (taglineWidget != null) ...<Widget>[
            const SizedBox(height: CityFixSpacing.xxs),
            taglineWidget,
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CityFixLogoMark(size: logoSize),
        const SizedBox(width: CityFixSpacing.sm),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[wordmark, ?taglineWidget],
          ),
        ),
      ],
    );
  }
}

/// Restrained architectural civic horizon watermark used in institutional footers.
class CityFixSkylineArt extends StatelessWidget {
  const CityFixSkylineArt({
    super.key,
    this.height = 100,
    this.wireframeOpacity = 0.28,
    this.backgroundColor,
  });

  final double height;
  final double wireframeOpacity;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _CivicHorizonPainter(
          lineOpacity: wireframeOpacity,
          backgroundColor: backgroundColor,
        ),
      ),
    );
  }
}

class _CivicHorizonPainter extends CustomPainter {
  const _CivicHorizonPainter({required this.lineOpacity, this.backgroundColor});

  final double lineOpacity;
  final Color? backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (backgroundColor != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor!);
    }

    final isDarkBg =
        backgroundColor != null && backgroundColor!.computeLuminance() < 0.2;
    final silhouetteColor = isDarkBg
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
        : CityFixColors.primaryAccent.withValues(alpha: 0.07);
    final strokeColor = isDarkBg
        ? const Color(0xFFFFFFFF).withValues(alpha: lineOpacity)
        : CityFixColors.primaryAccent.withValues(alpha: lineOpacity);

    const blocks = <(double x, double width, double heightFrac)>[
      (0.04, 0.10, 0.36),
      (0.16, 0.08, 0.50),
      (0.27, 0.11, 0.42),
      (0.42, 0.16, 0.68),
      (0.61, 0.10, 0.46),
      (0.74, 0.09, 0.56),
      (0.86, 0.10, 0.38),
    ];

    final fillPaint = Paint()..color = silhouetteColor;
    for (final b in blocks) {
      final bh = h * b.$3;
      canvas.drawRect(Rect.fromLTWH(w * b.$1, h - bh, w * b.$2, bh), fillPaint);
    }

    // Subtle dome silhouette over center municipal building
    final domeCenterX = w * 0.50;
    final domeBaseY = h * 0.32;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(domeCenterX, domeBaseY),
        width: w * 0.08,
        height: h * 0.28,
      ),
      3.14159,
      3.14159,
      true,
      fillPaint,
    );

    // Crisp architectural baseline
    canvas.drawLine(
      Offset(0, h - 1),
      Offset(w, h - 1),
      Paint()
        ..color = strokeColor
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _CivicHorizonPainter oldDelegate) =>
      oldDelegate.lineOpacity != lineOpacity ||
      oldDelegate.backgroundColor != backgroundColor;
}
