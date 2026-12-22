import 'dart:math';
import 'package:flutter/material.dart';

class DustSmokePopPainter extends CustomPainter {
  final double progress;
  final double cellSize;
  final Color accentColor;
  final bool isBigSmoke;
  final int seed;
  final Offset secondaryOffset;
  final int comboScale;

  const DustSmokePopPainter({
    required this.progress,
    required this.cellSize,
    required this.accentColor,
    required this.isBigSmoke,
    required this.seed,
    this.secondaryOffset = Offset.zero,
    this.comboScale = 1,
  });

  // Cok loblu kabarik karikatur duman/toz kumesi (alt golge + ana kutle + ust parlaklik)
  void _drawBillowingCluster(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double angle,
    required Color shadowColor,
    required Color bodyColor,
    required Color highlightColor,
    required double opacity,
  }) {
    if (radius <= 0.8 || opacity <= 0.008) return;

    final int aShadow = (opacity * 205).round().clamp(0, 255);
    final int aBody = (opacity * 248).round().clamp(0, 255);
    final int aRim = (opacity * 120).round().clamp(0, 255);
    final int aHigh = (opacity * 230).round().clamp(0, 255);

    final Offset sideA = Offset(cos(angle + 1.15), sin(angle + 1.15)) * (radius * 0.48);
    final Offset sideB = Offset(cos(angle - 1.10), sin(angle - 1.10)) * (radius * 0.44);
    final Offset downShift = Offset(0, radius * 0.16);

    // 1) Alt koyu duman/toz hacim golgesi
    final Paint shadowPaint = Paint()
      ..color = shadowColor.withAlpha(aShadow)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.24);
    canvas.drawCircle(center + downShift, radius * 0.94, shadowPaint);
    canvas.drawCircle(center + sideA + downShift * 0.7, radius * 0.66, shadowPaint);
    canvas.drawCircle(center + sideB + downShift * 0.7, radius * 0.62, shadowPaint);

    // 2) Yogun ana bulut kutlesi (3 birlesik pamuksu lob)
    final Rect mainRect = Rect.fromCircle(center: center, radius: radius * 1.05);
    final Paint bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          bodyColor.withAlpha(aBody),
          bodyColor.withAlpha((aBody * 0.86).round()),
          shadowColor.withAlpha(aRim),
          shadowColor.withAlpha(0),
        ],
        stops: const <double>[0.0, 0.54, 0.82, 1.0],
      ).createShader(mainRect);

    canvas.drawCircle(center, radius, bodyPaint);
    canvas.drawCircle(center + sideA, radius * 0.72, bodyPaint);
    canvas.drawCircle(center + sideB, radius * 0.68, bodyPaint);

    // 3) Ust kabarik isik tepesi
    final Offset topShift = Offset(-radius * 0.14, -radius * 0.20);
    final Rect hiRect = Rect.fromCircle(center: center + topShift, radius: radius * 0.68);
    final Paint hiPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          highlightColor.withAlpha(aHigh),
          highlightColor.withAlpha((aHigh * 0.45).round()),
          highlightColor.withAlpha(0),
        ],
        stops: const <double>[0.0, 0.60, 1.0],
      ).createShader(hiRect);
    canvas.drawCircle(center + topShift, radius * 0.66, hiPaint);
  }

  void _drawStarSparkle(Canvas canvas, Offset c, double r, Color color, int alpha) {
    if (r <= 0.5 || alpha <= 2) return;
    final Path star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy - r * 0.22, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy + r * 0.22, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy + r * 0.22, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy - r * 0.22, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(star, Paint()..color = color.withAlpha(alpha));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset targetCenter = Offset(size.width / 2, size.height / 2);
    // Iki tas carpistiginda bulut merkezi iki karenin birlesim hattindan patlar
    final Offset seamCenter = targetCenter + secondaryOffset * 0.34;
    final double t = progress.clamp(0.0, 1.0);
    final double phase = (seed % 11) * 0.57;
    final double boost = 1.0 + min(comboScale - 1, 4) * 0.08;

    if (!isBigSmoke) {
      // Normal birlesmede (Kademe 1->2 ve 2->3) hizli tatli toz pufu
      final double fade = (1.0 - t).clamp(0.0, 1.0);
      for (int i = 0; i < 5; i++) {
        final double a = phase + i * (2 * pi / 5) + t * 0.6;
        final double d = cellSize * (0.14 + 0.42 * t);
        _drawBillowingCluster(
          canvas,
          center: targetCenter + Offset(cos(a) * d, sin(a) * d),
          radius: cellSize * (0.24 + 0.14 * sin(t * pi)),
          angle: a,
          shadowColor: const Color(0xFFB08968),
          bodyColor: const Color(0xFFFFFDF8),
          highlightColor: Colors.white,
          opacity: 0.65 * fade,
        );
      }
      return;
    }

    // =========================================================================
    // STAGE 3 ★ + ★ => "TOZ DUMAN BIRBIRINE KATSIN" FIRTINASI!
    // =========================================================================
    const Color darkEarthSmoke = Color(0xFF6D4C3D);
    const Color cinnamonDust = Color(0xFFC68B59);
    const Color goldenSandDust = Color(0xFFE6B87D);
    const Color warmTaupeSmoke = Color(0xFF9C8574);
    const Color thickCreamSmoke = Color(0xFFF7EFE4);
    const Color pureWhiteSmoke = Color(0xFFFFFFFF);

    // 1) ZEMIN SOK DALGASI TOZ HALKASI (Toprak/Tarcin tozu tabana yayilir)
    if (t < 0.72) {
      final double wT = (t / 0.72).clamp(0.0, 1.0);
      final double ease = 1.0 - pow(1.0 - wT, 2.6).toDouble();
      final double shockR = cellSize * (0.35 + 1.55 * ease) * boost;
      final int shockAlpha = ((1.0 - wT) * 195).round().clamp(0, 255);

      final Paint dustRing = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * (0.36 * (1.0 - wT * 0.65))
        ..color = cinnamonDust.withAlpha(shockAlpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cellSize * 0.18);
      canvas.drawCircle(seamCenter, shockR, dustRing);
    }

    // 2) ILK CARPISMA PARLAMASI VE ISIK HUZMELERI (0.00 -> 0.34)
    if (t < 0.34) {
      final double rT = (t / 0.34).clamp(0.0, 1.0);
      final double rayOp = sin(rT * pi);
      final Paint rayP = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = (cellSize * 0.075 * (1.0 - rT * 0.5)).clamp(1.5, 7.0)
        ..color = const Color(0xFFFFFBEB)
            .withAlpha((rayOp * 245).round().clamp(0, 255));

      for (int i = 0; i < 10; i++) {
        final double ang = phase + i * (2 * pi / 10);
        final double r0 = cellSize * (0.12 + rT * 0.32);
        final double r1 =
            cellSize * (0.56 + rT * (i.isEven ? 1.05 : 0.74)) * boost;
        canvas.drawLine(
          seamCenter + Offset(cos(ang) * r0, sin(ang) * r0),
          seamCenter + Offset(cos(ang) * r1, sin(ang) * r1),
          rayP,
        );
      }
    }

    // 3) ALT KATMAN: TERS YONDE (CCW) DONEN KAVRUK TOZ & KOYU DUMAN BULUTLARI (10 KUME)
    const List<double> dustSpd = <double>[
      1.05, 0.82, 1.18, 0.90, 1.12, 0.78, 1.22, 0.86, 1.02, 0.94
    ];
    const List<double> dustRad = <double>[
      0.46, 0.38, 0.50, 0.41, 0.48, 0.36, 0.52, 0.40, 0.45, 0.39
    ];

    for (int i = 0; i < 10; i++) {
      final double ease = 1.0 - pow(1.0 - t, 2.3).toDouble();
      // Saat yonunun tersine (-1.45 rad) kivrilan toz girdabi
      final double swirlAng =
          phase + i * (2 * pi / 10) - ease * 1.45 + (i.isEven ? 0.15 : -0.12);
      final double dist =
          cellSize * (0.14 + 1.28 * dustSpd[i] * ease) * boost;

      // Cift kareden gelen tozlari birlestir
      final Offset originMix = (i % 3 == 0 && secondaryOffset != Offset.zero)
          ? (targetCenter + secondaryOffset * (0.75 * (1.0 - ease * 0.5)))
          : seamCenter;

      final Offset pos = originMix +
          Offset(
            cos(swirlAng) * dist,
            sin(swirlAng) * dist - cellSize * 0.10 * t,
          );

      final double puffGrow = sin(min(1.0, 0.22 + t * 0.85) * pi * 0.84);
      final double r =
          cellSize * dustRad[i] * (0.62 + 0.70 * puffGrow) * boost;
      final double op =
          (1.0 - pow(t, 1.50).toDouble()).clamp(0.0, 1.0) * 0.94;

      _drawBillowingCluster(
        canvas,
        center: pos,
        radius: r,
        angle: swirlAng,
        shadowColor: darkEarthSmoke,
        bodyColor: i.isEven ? cinnamonDust : goldenSandDust,
        highlightColor: Color.lerp(goldenSandDust, accentColor, 0.28)!,
        opacity: op,
      );
    }

    // 4) MERKEZ YOGUN CARPISMA KAZANI (Toz ve dumanin ortada kaynadigi an: 0.00 -> 0.74)
    if (t < 0.74) {
      final double cT = (t / 0.74).clamp(0.0, 1.0);
      final double popScale =
          Curves.easeOutBack.transform(min(1.0, cT * 1.85));
      final double cFade =
          cT < 0.34 ? 1.0 : ((1.0 - cT) / 0.66).clamp(0.0, 1.0);

      // Ikinci karenin merkezinden firlayip ana buluta karisan duman topu
      if (secondaryOffset != Offset.zero) {
        final Offset secPos =
            targetCenter + secondaryOffset * (0.85 * (1.0 - cT * 0.55));
        _drawBillowingCluster(
          canvas,
          center: secPos,
          radius: cellSize * (0.42 + 0.38 * popScale) * boost,
          angle: -cT * 2.0,
          shadowColor: darkEarthSmoke,
          bodyColor: thickCreamSmoke,
          highlightColor: pureWhiteSmoke,
          opacity: 0.95 * cFade,
        );
      }

      // Ana merkez dev duman obegi
      _drawBillowingCluster(
        canvas,
        center: seamCenter,
        radius: cellSize * (0.48 + 0.52 * popScale) * boost,
        angle: cT * 2.2,
        shadowColor: warmTaupeSmoke,
        bodyColor: thickCreamSmoke,
        highlightColor: pureWhiteSmoke,
        opacity: 0.98 * cFade,
      );
    }

    // 5) UST KATMAN: SAAT YONUNDE (CW) DONUP YUKSELEN KABARIK BEYAZ DUMANLAR (12 KUME)
    const List<double> smokeSpd = <double>[
      0.72, 0.98, 0.64, 1.08, 0.80, 1.14, 0.68, 0.94, 0.76, 1.04, 0.85, 0.92
    ];
    const List<double> smokeRad = <double>[
      0.44, 0.36, 0.48, 0.35, 0.42, 0.38, 0.46, 0.37, 0.43, 0.36, 0.41, 0.39
    ];

    for (int i = 0; i < 12; i++) {
      final double delay = (i % 4) * 0.025;
      if (t <= delay) continue;
      final double sT = ((t - delay) / (1.0 - delay)).clamp(0.0, 1.0);
      final double ease = 1.0 - pow(1.0 - sT, 2.15).toDouble();

      // Saat yonunde (+1.35 rad) donerek alttaki tarcin tozunun icine girer!
      final double swirlAng =
          phase * 0.7 + i * (2 * pi / 12) + ease * 1.35;
      final double dist =
          cellSize * (0.10 + 1.12 * smokeSpd[i] * ease) * boost;

      final Offset baseOrigin = (i.isOdd && secondaryOffset != Offset.zero)
          ? (targetCenter + secondaryOffset * (0.68 * (1.0 - ease * 0.45)))
          : seamCenter;

      final Offset pos = baseOrigin +
          Offset(
            cos(swirlAng) * dist,
            sin(swirlAng) * dist - cellSize * 0.24 * sT,
          );

      final double grow = sin(min(1.0, 0.26 + sT * 0.82) * pi * 0.85);
      final double r =
          cellSize * smokeRad[i] * (0.60 + 0.72 * grow) * boost;
      final double op =
          (1.0 - pow(sT, 1.65).toDouble()).clamp(0.0, 1.0) * 0.95;

      _drawBillowingCluster(
        canvas,
        center: pos,
        radius: r,
        angle: swirlAng,
        shadowColor: i % 3 == 0 ? cinnamonDust : warmTaupeSmoke,
        bodyColor: i.isEven ? pureWhiteSmoke : thickCreamSmoke,
        highlightColor: pureWhiteSmoke,
        opacity: op,
      );
    }

    // 6) KARIKATUR GIRDAP / RUZGAR CIZGILERI (Toz ve dumanin karisma hareketi)
    if (t > 0.05 && t < 0.82) {
      final double wT = ((t - 0.05) / 0.77).clamp(0.0, 1.0);
      final int arcAlpha = (sin(wT * pi) * 195).round().clamp(0, 255);
      final Paint arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = (cellSize * 0.048 * (1.0 - wT * 0.5)).clamp(1.2, 4.2)
        ..color = pureWhiteSmoke.withAlpha(arcAlpha);

      for (int i = 0; i < 4; i++) {
        final double rArc =
            cellSize * (0.38 + i * 0.16 + wT * 0.72) * boost;
        final double startA =
            phase + i * (pi / 2) + wT * (i.isEven ? 2.4 : -2.2);
        canvas.drawArc(
          Rect.fromCircle(center: seamCenter, radius: rArc),
          startA,
          0.95 * (1.0 - wT * 0.35),
          false,
          arcPaint,
        );
      }
    }

    // 7) ETRAFA SACILAN KAHVE/BISKUVI KIRINTILARI, TOZ TOPAKLARI VE YILDIZ PARILTILARI
    for (int i = 0; i < 18; i++) {
      if (t < 0.06) continue;
      final double pT = ((t - 0.06) / 0.94).clamp(0.0, 1.0);
      final double ease = 1.0 - pow(1.0 - pT, 2.2).toDouble();
      final double ang = phase * 1.4 + i * (2 * pi / 18) + (i % 3) * 0.09;
      final double maxDist =
          cellSize * (0.72 + (i % 5) * 0.22) * boost;
      // Hafif yercekimi ivmesiyle savrulan toz zerrecikleri
      final Offset crumbPos = seamCenter +
          Offset(
            cos(ang) * maxDist * ease,
            sin(ang) * maxDist * ease + cellSize * 0.22 * pT * pT,
          );

      final int alpha = ((1.0 - pT) * 245).round().clamp(0, 255);
      final double cRadius =
          cellSize * (i % 4 == 0 ? 0.068 : 0.045) * (1.0 - pT * 0.45);

      Color crumbCol;
      if (i % 4 == 0) {
        crumbCol = accentColor;
      } else if (i % 4 == 1) {
        crumbCol = const Color(0xFF78350F);
      } else if (i % 4 == 2) {
        crumbCol = const Color(0xFFF59E0B);
      } else {
        crumbCol = pureWhiteSmoke;
      }

      canvas.drawCircle(
        crumbPos,
        cRadius,
        Paint()..color = crumbCol.withAlpha(alpha),
      );
    }

    // 8) Dumanin icinden cikan 6 adet parlak 4 koseli yildiz (✦)
    for (int i = 0; i < 6; i++) {
      if (t < 0.12 || t > 0.92) continue;
      final double st = ((t - 0.12) / 0.80).clamp(0.0, 1.0);
      final double ang = phase + i * (pi / 3) + 0.28;
      final double dist = cellSize * (0.52 + 0.78 * st) * boost;
      final Offset sPos = seamCenter +
          Offset(cos(ang) * dist, sin(ang) * dist - cellSize * 0.12 * st);
      final double twinkle = sin(st * pi) * (0.7 + 0.3 * cos(st * 14 + i));
      _drawStarSparkle(
        canvas,
        sPos,
        cellSize * 0.13 * sin(st * pi),
        i.isEven ? const Color(0xFFFEF08A) : Colors.white,
        (twinkle * 250).round().clamp(0, 255),
      );
    }
  }

  @override
  bool shouldRepaint(covariant DustSmokePopPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isBigSmoke != isBigSmoke ||
        oldDelegate.seed != seed;
  }
}