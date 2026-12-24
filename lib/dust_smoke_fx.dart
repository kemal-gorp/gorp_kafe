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

  void _drawSparkle4(Canvas canvas, Offset c, double r, Color color, int alpha) {
    if (r <= 0.5 || alpha <= 2) return;
    final Path p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy - r * 0.22, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy + r * 0.22, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy + r * 0.22, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy - r * 0.22, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = color.withAlpha(alpha.clamp(0, 255)));
  }

  void _drawComicPuff(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double opacity,
    required double outAngle,
    bool drawOutline = true,
  }) {
    if (radius <= 1.0 || opacity <= 0.01) return;
    final int aFill = (opacity * 252).round().clamp(0, 255);
    final int aShade = (opacity * 195).round().clamp(0, 255);
    final int aLine = (opacity * 215).round().clamp(0, 255);

    canvas.drawCircle(
      center + Offset(0, radius * 0.14),
      radius * 0.96,
      Paint()..color = const Color(0xFFDAB07C).withAlpha(aShade),
    );

    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint body = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.30),
        radius: 0.95,
        colors: <Color>[
          const Color(0xFFFFFDF8).withAlpha(aFill),
          const Color(0xFFF9EFE0).withAlpha(aFill),
          const Color(0xFFEBD1AE).withAlpha(aFill),
        ],
        stops: const <double>[0.0, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, body);

    if (drawOutline) {
      final Paint rim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cellSize * 0.036).clamp(1.4, 2.6)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFB57E46).withAlpha(aLine);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.98),
        outAngle - 1.18,
        2.36,
        false,
        rim,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.clamp(0.0, 1.0);
    final double fade = t < 0.62 ? 1.0 : ((1.0 - t) / 0.38).clamp(0.0, 1.0);
    if (fade <= 0.005) return;

    final Offset origin = Offset(size.width / 2, size.height / 2) +
        secondaryOffset * (0.18 * (1.0 - t));
    final Random rng = Random(seed * 97 + 13);
    final double popGrow = Curves.easeOutBack.transform((t / 0.42).clamp(0.0, 1.0));
    final double drift = Curves.easeOutCubic.transform(t);
    final double baseR = isBigSmoke ? cellSize * 0.98 : cellSize * 0.50;

    final double glowR = baseR * (1.45 + 0.55 * drift);
    final Paint glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFDE68A).withAlpha((fade * 185).round().clamp(0, 255)),
          const Color(0xFFF59E0B).withAlpha((fade * 95).round().clamp(0, 255)),
          const Color(0x00F59E0B),
        ],
        stops: const <double>[0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: origin, radius: glowR));
    canvas.drawCircle(origin, glowR, glowPaint);

    final int rayCount = isBigSmoke ? 12 : 6;
    final Paint rayPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFDE68A).withAlpha((fade * 185).round().clamp(0, 255));
    for (int i = 0; i < rayCount; i++) {
      final double ang = (i / rayCount) * pi * 2 + 0.22;
      final double rIn = baseR * (0.45 + 0.35 * drift);
      final double rOut = baseR * (1.18 + 0.72 * drift) * (i.isEven ? 1.12 : 0.88);
      rayPaint.strokeWidth = (isBigSmoke ? 2.4 : 1.5) * (1.0 - 0.45 * t);
      canvas.drawLine(
        origin + Offset(cos(ang), sin(ang)) * rIn,
        origin + Offset(cos(ang), sin(ang)) * rOut,
        rayPaint,
      );
    }

    if (isBigSmoke) {
      const List<double> jetAngles = <double>[-0.78, 0.78, 2.36, -2.36];
      final Paint streakPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cellSize * 0.042).clamp(1.6, 2.8)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFDF3E1).withAlpha((fade * 220).round().clamp(0, 255));
      final Paint streakBorder = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cellSize * 0.072).clamp(2.8, 4.4)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFC48A4E).withAlpha((fade * 165).round().clamp(0, 255));

      for (final double ja in jetAngles) {
        final Offset dir = Offset(cos(ja), sin(ja));
        final Offset perp = Offset(-dir.dy, dir.dx);
        final double jetStart = baseR * (0.72 + 0.20 * drift);
        final double jetEnd = baseR * (1.36 + 0.50 * drift);

        for (final double s in <double>[-0.11, 0.11]) {
          final Offset p1 = origin + dir * jetStart + perp * (cellSize * s * 0.55);
          final Offset p2 = origin + dir * (jetEnd * 0.92) + perp * (cellSize * s * 1.15);
          canvas.drawLine(p1, p2, streakBorder);
          canvas.drawLine(p1, p2, streakPaint);
        }

        final Offset tip = origin + dir * jetEnd;
        final double tipR = cellSize * (0.20 - 0.05 * t).clamp(0.08, 0.24) * popGrow;
        _drawComicPuff(canvas, center: tip + perp * (tipR * 0.52), radius: tipR * 0.85, opacity: fade, outAngle: ja + 0.45);
        _drawComicPuff(canvas, center: tip - perp * (tipR * 0.48), radius: tipR * 0.78, opacity: fade, outAngle: ja - 0.45);
      }
    }

    final Offset shadowCenter = origin + Offset(0, baseR * 0.14);
    final double shadowR = baseR * 1.08 * popGrow;
    if (shadowR > 1.0) {
      canvas.drawCircle(
        shadowCenter,
        shadowR,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFF5A3314).withAlpha((fade * 82).round().clamp(0, 255)),
              const Color(0xFF5A3314).withAlpha((fade * 30).round().clamp(0, 255)),
              const Color(0x005A3314),
            ],
            stops: const <double>[0.0, 0.68, 1.0],
          ).createShader(Rect.fromCircle(center: shadowCenter, radius: shadowR)),
      );
    }

    final int outerCount = isBigSmoke ? 9 : 6;
    for (int i = 0; i < outerCount; i++) {
      final double ang = (i / outerCount) * pi * 2 + (rng.nextDouble() - 0.5) * 0.22;
      final double dist = baseR * (0.52 + 0.24 * drift) * (0.90 + (i % 3) * 0.08);
      final double pr = baseR * (isBigSmoke ? (0.44 + (i % 2) * 0.08) : 0.36) * popGrow;
      _drawComicPuff(
        canvas,
        center: origin + Offset(cos(ang), sin(ang)) * dist,
        radius: pr * (1.0 - 0.12 * t),
        opacity: fade,
        outAngle: ang,
      );
    }

    _drawComicPuff(
      canvas,
      center: origin,
      radius: baseR * 0.62 * popGrow * (1.0 - 0.08 * t),
      opacity: fade,
      outAngle: -pi / 2,
      drawOutline: false,
    );

    if (isBigSmoke) {
      final Paint curlPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cellSize * 0.032).clamp(1.2, 2.2)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFCFA06B).withAlpha((fade * 175).round().clamp(0, 255));
      canvas.drawArc(
        Rect.fromCircle(center: origin + Offset(-baseR * 0.14, -baseR * 0.06), radius: baseR * 0.34 * popGrow),
        -2.3,
        2.1,
        false,
        curlPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: origin + Offset(baseR * 0.18, baseR * 0.10), radius: baseR * 0.28 * popGrow),
        -0.5,
        2.0,
        false,
        curlPaint,
      );
    }

    final int crumbCount = isBigSmoke ? 10 : 4;
    final Paint crumbFill = Paint()..style = PaintingStyle.fill;
    final Paint crumbRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFF6E3F19).withAlpha((fade * 200).round().clamp(0, 255));

    for (int i = 0; i < crumbCount; i++) {
      final double ang = (i / crumbCount) * pi * 2 + rng.nextDouble() * 0.45;
      final double dist = baseR * (0.78 + 0.88 * drift) * (0.82 + rng.nextDouble() * 0.34);
      final Offset pos = origin + Offset(cos(ang), sin(ang)) * dist;
      final double cr = (cellSize * (0.055 + (i % 3) * 0.016)) * (1.0 - 0.3 * t);
      crumbFill.color = (i.isEven ? const Color(0xFFD99B52) : const Color(0xFFB87638))
          .withAlpha((fade * 235).round().clamp(0, 255));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(ang + t * 2.4);
      final RRect rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: cr * 1.6, height: cr * 1.15),
        Radius.circular(cr * 0.4),
      );
      canvas.drawRRect(rr, crumbFill);
      canvas.drawRRect(rr, crumbRim);
      canvas.restore();
    }

    final int starCount = isBigSmoke ? 8 : 4;
    for (int i = 0; i < starCount; i++) {
      final double ang = (i / starCount) * pi * 2 + 0.38;
      final double dist = baseR * (0.95 + 0.72 * drift) * (i.isEven ? 1.08 : 0.86);
      final Offset sc = origin + Offset(cos(ang), sin(ang)) * dist;
      final double sr = cellSize * (isBigSmoke ? (i.isEven ? 0.14 : 0.09) : 0.09) * (0.65 + 0.35 * sin(t * pi));
      _drawSparkle4(canvas, sc, sr, const Color(0xFFFDE68A), (fade * 230).round());
      _drawSparkle4(canvas, sc, sr * 0.55, Colors.white, (fade * 250).round());
    }
  }

  @override
  bool shouldRepaint(covariant DustSmokePopPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isBigSmoke != isBigSmoke ||
        oldDelegate.seed != seed;
  }
}

class CorridorLightOverlay extends StatefulWidget {
  final List<Offset> points;
  final double cellSize;
  final double gridW;
  final double gridH;

  const CorridorLightOverlay({
    super.key,
    required this.points,
    required this.cellSize,
    required this.gridW,
    required this.gridH,
  });

  @override
  State<CorridorLightOverlay> createState() => _CorridorLightOverlayState();
}

class _CorridorLightOverlayState extends State<CorridorLightOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 950))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.length < 2) return const SizedBox.shrink();
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (BuildContext context, Widget? child) => SizedBox(
            width: widget.gridW,
            height: widget.gridH,
            child: CustomPaint(
              painter: _CorridorBeamPainter(
                points: widget.points,
                cellSize: widget.cellSize,
                phase: _ctrl.value,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CorridorBeamPainter extends CustomPainter {
  final List<Offset> points;
  final double cellSize;
  final double phase;

  const _CorridorBeamPainter({
    required this.points,
    required this.cellSize,
    required this.phase,
  });

  Path _buildRoundedPath(List<Offset> pts, double cornerR) {
    final Path path = Path();
    if (pts.length < 2) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length - 1; i++) {
      final Offset prev = pts[i - 1];
      final Offset curr = pts[i];
      final Offset next = pts[i + 1];
      final Offset v1 = curr - prev;
      final Offset v2 = next - curr;
      final double d1 = v1.distance;
      final double d2 = v2.distance;
      if (d1 < 1.0 || d2 < 1.0) {
        path.lineTo(curr.dx, curr.dy);
        continue;
      }
      final double cut = min(cornerR, min(d1 * 0.45, d2 * 0.45));
      final Offset pBefore = curr - (v1 / d1) * cut;
      final Offset pAfter = curr + (v2 / d2) * cut;
      path.lineTo(pBefore.dx, pBefore.dy);
      path.quadraticBezierTo(curr.dx, curr.dy, pAfter.dx, pAfter.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final Path beam = _buildRoundedPath(points, cellSize * 0.30);

    canvas.drawPath(
      beam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.56
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0x2CFBBF24),
    );
    canvas.drawPath(
      beam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.45
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0x58FBBF24),
    );
    canvas.drawPath(
      beam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.34
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0x9EF59E0B),
    );
    canvas.drawPath(
      beam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.24
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xDCFDE047),
    );
    canvas.drawPath(
      beam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xE8FEF9C3),
    );

    final double spacing = (cellSize * 0.56).clamp(20.0, 44.0);
    final double chevSize = (cellSize * 0.11).clamp(4.5, 8.5);
    final Paint chevPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (cellSize * 0.042).clamp(1.8, 3.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xEBFFFFFF);

    for (final metric in beam.computeMetrics()) {
      final double total = metric.length;
      if (total < cellSize * 0.35) continue;
      double d = (phase * spacing) + cellSize * 0.22;
      while (d < total - cellSize * 0.26) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) {
          canvas.save();
          canvas.translate(tangent.position.dx, tangent.position.dy);
          canvas.rotate(-tangent.angle);
          final Path ch = Path()
            ..moveTo(-chevSize * 0.75, -chevSize)
            ..lineTo(chevSize * 0.55, 0)
            ..lineTo(-chevSize * 0.75, chevSize);
          canvas.drawPath(ch, chevPaint);
          canvas.restore();
        }
        d += spacing;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CorridorBeamPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.points != points;
}

class TargetLockOverlay extends StatefulWidget {
  final double size;
  const TargetLockOverlay({super.key, required this.size});

  @override
  State<TargetLockOverlay> createState() => _TargetLockOverlayState();
}

class _TargetLockOverlayState extends State<TargetLockOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (BuildContext context, Widget? child) => SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(painter: _TargetLockPainter(pulse: _ctrl.value)),
          ),
        ),
      ),
    );
  }
}

class _TargetLockPainter extends CustomPainter {
  final double pulse;
  const _TargetLockPainter({required this.pulse});

  void _sparkle(Canvas canvas, Offset c, double r) {
    final Path p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.2, c.dy - r * 0.2, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.2, c.dy + r * 0.2, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.2, c.dy + r * 0.2, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.2, c.dy - r * 0.2, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xCCBBF7D0));
    canvas.drawCircle(c, r * 0.28, Paint()..color = Colors.white);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double pad = -2.2 - pulse * 1.6;
    final Rect r = Rect.fromLTRB(pad, pad, size.width - pad, size.height - pad);
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(13));

    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..color = const Color(0x3622C55E),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..color = const Color(0x7A22C55E),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xEE4ADE80),
    );

    final double arm = size.width * 0.27;
    const double cr = 11.0;
    final Paint outerBr = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF16A34A);
    final Paint innerBr = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFDCFCE7);

    final List<Path> corners = <Path>[
      Path()..moveTo(r.left, r.top + arm)..lineTo(r.left, r.top + cr)..quadraticBezierTo(r.left, r.top, r.left + cr, r.top)..lineTo(r.left + arm, r.top),
      Path()..moveTo(r.right - arm, r.top)..lineTo(r.right - cr, r.top)..quadraticBezierTo(r.right, r.top, r.right, r.top + cr)..lineTo(r.right, r.top + arm),
      Path()..moveTo(r.left, r.bottom - arm)..lineTo(r.left, r.bottom - cr)..quadraticBezierTo(r.left, r.bottom, r.left + cr, r.bottom)..lineTo(r.left + arm, r.bottom),
      Path()..moveTo(r.right - arm, r.bottom)..lineTo(r.right - cr, r.bottom)..quadraticBezierTo(r.right, r.bottom, r.right, r.bottom - cr)..lineTo(r.right, r.bottom - arm),
    ];
    for (final Path cp in corners) {
      canvas.drawPath(cp, outerBr);
      canvas.drawPath(cp, innerBr);
    }

    _sparkle(canvas, Offset(r.right + 1, r.top + 2), 4.5 + 2.2 * pulse);
    _sparkle(canvas, Offset(r.left + 1, r.bottom - 1), 6.2 - 1.8 * pulse);
  }

  @override
  bool shouldRepaint(covariant _TargetLockPainter oldDelegate) => oldDelegate.pulse != pulse;
}

class DragMotionArcs extends StatelessWidget {
  final double size;
  final Widget child;
  const DragMotionArcs({super.key, required this.size, required this.child});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DragMotionArcsPainter(), child: child);
}

class _DragMotionArcsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect r1 = Rect.fromLTWH(-5, -5, size.width + 10, size.height + 10);
    final Rect r2 = Rect.fromLTWH(-9, -9, size.width + 18, size.height + 18);
    final Paint p1 = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0..strokeCap = StrokeCap.round..color = const Color(0xCCFEF3C7);
    final Paint p2 = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..strokeCap = StrokeCap.round..color = const Color(0x88FDE68A);
    canvas.drawArc(r1, -0.85, 0.72, false, p1);
    canvas.drawArc(r2, -0.78, 0.56, false, p2);
    canvas.drawArc(r1, 0.22, 0.65, false, p1);
    canvas.drawArc(r2, 0.28, 0.50, false, p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KafeSparkleStar extends StatelessWidget {
  final double size;
  final Color color;
  const KafeSparkleStar({super.key, this.size = 12, this.color = const Color(0xFFFDE68A)});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _StarSparklePainter(color: color)));
}

class _StarSparklePainter extends CustomPainter {
  final Color color;
  const _StarSparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;
    final Path p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy - r * 0.22, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.22, c.dy + r * 0.22, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy + r * 0.22, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.22, c.dy - r * 0.22, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawCircle(c, r * 0.24, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _StarSparklePainter oldDelegate) => oldDelegate.color != color;
}

class KafeDiamondIcon extends StatelessWidget {
  final double size;
  const KafeDiamondIcon({super.key, this.size = 13});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _DiamondPainter()));
}

class _DiamondPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawPath(Path()..moveTo(w * 0.24, h * 0.14)..lineTo(w * 0.50, h * 0.14)..lineTo(w * 0.34, h * 0.40)..lineTo(w * 0.06, h * 0.40)..close(), Paint()..color = const Color(0xFFE0F2FE));
    canvas.drawPath(Path()..moveTo(w * 0.50, h * 0.14)..lineTo(w * 0.66, h * 0.40)..lineTo(w * 0.34, h * 0.40)..close(), Paint()..color = const Color(0xFFBAE6FD));
    canvas.drawPath(Path()..moveTo(w * 0.50, h * 0.14)..lineTo(w * 0.76, h * 0.14)..lineTo(w * 0.94, h * 0.40)..lineTo(w * 0.66, h * 0.40)..close(), Paint()..color = const Color(0xFF7DD3FC));
    canvas.drawPath(Path()..moveTo(w * 0.06, h * 0.40)..lineTo(w * 0.34, h * 0.40)..lineTo(w * 0.50, h * 0.92)..close(), Paint()..color = const Color(0xFF38BDF8));
    canvas.drawPath(Path()..moveTo(w * 0.34, h * 0.40)..lineTo(w * 0.66, h * 0.40)..lineTo(w * 0.50, h * 0.92)..close(), Paint()..color = const Color(0xFF0EA5E9));
    canvas.drawPath(Path()..moveTo(w * 0.66, h * 0.40)..lineTo(w * 0.94, h * 0.40)..lineTo(w * 0.50, h * 0.92)..close(), Paint()..color = const Color(0xFF0284C7));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KafeTrophyBadge extends StatelessWidget {
  final double size;
  const KafeTrophyBadge({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _TrophyBadgePainter()));
}

class _TrophyBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD97706);

    canvas.drawArc(Rect.fromLTWH(w * 0.06, h * 0.17, w * 0.24, h * 0.28), pi * 0.5, pi * 1.15, false, stroke);
    canvas.drawArc(Rect.fromLTWH(w * 0.70, h * 0.17, w * 0.24, h * 0.28), -pi * 0.65, pi * 1.15, false, stroke);

    final Path cup = Path()
      ..moveTo(w * 0.22, h * 0.12)
      ..lineTo(w * 0.78, h * 0.12)
      ..quadraticBezierTo(w * 0.77, h * 0.54, w * 0.50, h * 0.60)
      ..quadraticBezierTo(w * 0.23, h * 0.54, w * 0.22, h * 0.12)
      ..close();
    final Paint goldGrad = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFB45309)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(cup, goldGrad);
    canvas.drawPath(cup, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFF92400E));

    canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.68), width: w * 0.14, height: h * 0.16), goldGrad);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.80), width: w * 0.42, height: h * 0.10), const Radius.circular(3)), goldGrad);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.89), width: w * 0.54, height: h * 0.10), const Radius.circular(3)), Paint()..color = const Color(0xFF78350F));
    canvas.drawLine(Offset(w * 0.33, h * 0.20), Offset(w * 0.36, h * 0.44), Paint()..strokeWidth = w * 0.055..strokeCap = StrokeCap.round..color = Colors.white.withAlpha(175));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KafeMedalBadge extends StatelessWidget {
  final int rank;
  const KafeMedalBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    if (rank > 3) {
      return Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF3E6D3),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xFFD5B893)),
        ),
        child: Text(
          '#$rank',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF5C3A21)),
        ),
      );
    }
    return SizedBox(
      width: 28,
      height: 30,
      child: CustomPaint(
        painter: _RibbonMedalPainter(rank: rank),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: rank == 2 ? const Color(0xFF334155) : const Color(0xFF5C2D0C),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonMedalPainter extends CustomPainter {
  final int rank;
  const _RibbonMedalPainter({required this.rank});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Color ribbonCol = rank == 1
        ? const Color(0xFFDC2626)
        : (rank == 2 ? const Color(0xFF2563EB) : const Color(0xFFC2410C));
    final List<Color> medalCols = rank == 1
        ? const <Color>[Color(0xFFFEF08A), Color(0xFFF59E0B), Color(0xFFB45309)]
        : (rank == 2
            ? const <Color>[Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF64748B)]
            : const <Color>[Color(0xFFFED7AA), Color(0xFFEA580C), Color(0xFF9A3412)]);

    canvas.drawPath(Path()..moveTo(w * 0.34, h * 0.56)..lineTo(w * 0.18, h * 0.95)..lineTo(w * 0.33, h * 0.87)..lineTo(w * 0.44, h * 0.97)..lineTo(w * 0.49, h * 0.60)..close(), Paint()..color = ribbonCol);
    canvas.drawPath(Path()..moveTo(w * 0.66, h * 0.56)..lineTo(w * 0.82, h * 0.95)..lineTo(w * 0.67, h * 0.87)..lineTo(w * 0.56, h * 0.97)..lineTo(w * 0.51, h * 0.60)..close(), Paint()..color = ribbonCol.withAlpha(220));

    final Offset c = Offset(w * 0.50, h * 0.40);
    final double r = w * 0.38;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: medalCols,
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = medalCols.last);
    canvas.drawCircle(c, r * 0.74, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.0..color = Colors.white.withAlpha(165));
  }

  @override
  bool shouldRepaint(covariant _RibbonMedalPainter oldDelegate) => oldDelegate.rank != rank;
}