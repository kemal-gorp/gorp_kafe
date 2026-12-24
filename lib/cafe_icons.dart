import 'dart:math';
import 'package:flutter/material.dart';

class CafeIconPainter extends CustomPainter {
  final int familyId;
  final int stage;

  const CafeIconPainter({required this.familyId, required this.stage});

  static const Color _kInk = Color(0xFF43210E);

  Paint _ink(double w, [double mult = 0.036]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = (w * mult).clamp(1.1, 2.8)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = _kInk;

  void _floorShadow(Canvas c, double cx, double cy, double rx, double ry) {
    c.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      Paint()..color = const Color(0x2E5C3412),
    );
  }

  void _steam(Canvas c, double x, double y, double h, double w) {
    final Paint sp = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.028).clamp(0.9, 2.0)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x99C49B72);
    c.drawPath(
      Path()..moveTo(x, y)..quadraticBezierTo(x - w * 0.05, y - h * 0.45, x + w * 0.02, y - h * 0.9),
      sp,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    switch (familyId % 12) {
      case 0:
        _paintCoffee(canvas, w, h, stage);
        break;
      case 1:
        _paintTea(canvas, w, h, stage);
        break;
      case 2:
        _paintBakery(canvas, w, h, stage);
        break;
      case 3:
        _paintPastry(canvas, w, h, stage);
        break;
      case 4:
        _paintSweets(canvas, w, h, stage);
        break;
      case 5:
        _paintIceCream(canvas, w, h, stage);
        break;
      case 6:
        _paintSherbet(canvas, w, h, stage);
        break;
      case 7:
        _paintWaffle(canvas, w, h, stage);
        break;
      case 8:
        _paintJuiceBar(canvas, w, h, stage);
        break;
      case 9:
        _paintBistro(canvas, w, h, stage);
        break;
      case 10:
        _paintSushi(canvas, w, h, stage);
        break;
      default:
        _paintPizza(canvas, w, h, stage);
        break;
    }
  }

  void _paintCoffee(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.78, w * 0.34, h * 0.10);
      void bean(double cx, double cy, double ang, Color light, Color dark) {
        c.save();
        c.translate(cx, cy);
        c.rotate(ang);
        final Rect r = Rect.fromCenter(center: Offset.zero, width: w * 0.34, height: h * 0.45);
        c.drawOval(
          r,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[light, dark],
            ).createShader(r),
        );
        c.drawOval(r, ink);
        c.drawPath(
          Path()..moveTo(-w * 0.01, -h * 0.17)..cubicTo(w * 0.07, -h * 0.04, -w * 0.07, h * 0.05, w * 0.01, h * 0.17),
          _ink(w, 0.032),
        );
        c.drawOval(
          Rect.fromCenter(center: Offset(-w * 0.07, -h * 0.08), width: w * 0.06, height: h * 0.13),
          Paint()..color = Colors.white.withAlpha(70),
        );
        c.restore();
      }

      bean(w * 0.53, h * 0.32, 0.35, const Color(0xFF8C4A20), const Color(0xFF4E230B));
      bean(w * 0.33, h * 0.58, -0.45, const Color(0xFF9C5427), const Color(0xFF56280E));
      bean(w * 0.65, h * 0.60, 0.48, const Color(0xFF7D3F19), const Color(0xFF421C08));
    } else if (stg == 2) {
      _floorShadow(c, w * 0.48, h * 0.80, w * 0.36, h * 0.09);
      _steam(c, w * 0.42, h * 0.25, h * 0.14, w);
      _steam(c, w * 0.54, h * 0.23, h * 0.15, w);
      final Rect saucer = Rect.fromCenter(center: Offset(w * 0.48, h * 0.72), width: w * 0.74, height: h * 0.22);
      c.drawOval(
        saucer,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFFFFF), Color(0xFFE2D8CC)],
          ).createShader(saucer),
      );
      c.drawOval(saucer, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.74, h * 0.50), width: w * 0.20, height: h * 0.22), _ink(w, 0.055)..color = const Color(0xFFF3ECE2));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.74, h * 0.50), width: w * 0.20, height: h * 0.22), ink);

      final Path cup = Path()
        ..moveTo(w * 0.23, h * 0.37)
        ..lineTo(w * 0.73, h * 0.37)
        ..quadraticBezierTo(w * 0.71, h * 0.71, w * 0.48, h * 0.71)
        ..quadraticBezierTo(w * 0.25, h * 0.71, w * 0.23, h * 0.37)
        ..close();
      c.drawPath(
        cup,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF3ECE3), Color(0xFFDAD0C3)],
          ).createShader(Rect.fromLTWH(w * 0.22, h * 0.35, w * 0.52, h * 0.38)),
      );
      c.drawPath(cup, ink);
      final Rect rim = Rect.fromCenter(center: Offset(w * 0.48, h * 0.37), width: w * 0.50, height: h * 0.16);
      c.drawOval(rim, Paint()..color = const Color(0xFFFFFDF9));
      c.drawOval(rim, ink);
      final Rect coffee = Rect.fromCenter(center: Offset(w * 0.48, h * 0.38), width: w * 0.42, height: h * 0.11);
      c.drawOval(coffee, Paint()..color = const Color(0xFF4A200A));
      c.drawArc(coffee, -2.6, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFC88A4B));
    } else {
      _floorShadow(c, w * 0.48, h * 0.87, w * 0.24, h * 0.06);
      c.drawArc(Rect.fromLTWH(w * 0.62, h * 0.36, w * 0.21, h * 0.26), -pi * 0.45, pi * 0.95, false, _ink(w, 0.055)..color = const Color(0xFFD6E4EE));
      c.drawArc(Rect.fromLTWH(w * 0.62, h * 0.36, w * 0.21, h * 0.26), -pi * 0.45, pi * 0.95, false, ink);
      c.drawRect(Rect.fromCenter(center: Offset(w * 0.48, h * 0.77), width: w * 0.11, height: h * 0.11), Paint()..color = const Color(0xFFDCE8F2));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.48, h * 0.84), width: w * 0.34, height: h * 0.09), Paint()..color = const Color(0xFFC5D8E8));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.48, h * 0.84), width: w * 0.34, height: h * 0.09), ink);

      final Path glass = Path()
        ..moveTo(w * 0.27, h * 0.27)
        ..lineTo(w * 0.69, h * 0.27)
        ..quadraticBezierTo(w * 0.66, h * 0.72, w * 0.48, h * 0.72)
        ..quadraticBezierTo(w * 0.30, h * 0.72, w * 0.27, h * 0.27)
        ..close();
      c.drawPath(
        glass,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFFBEB), Color(0xFFD9A066), Color(0xFF8C4F23), Color(0xFFF3E2C7)],
            stops: <double>[0.0, 0.32, 0.72, 1.0],
          ).createShader(Rect.fromLTWH(w * 0.27, h * 0.27, w * 0.42, h * 0.46)),
      );
      c.drawPath(glass, ink);
      final Path foam = Path()
        ..moveTo(w * 0.27, h * 0.28)
        ..quadraticBezierTo(w * 0.36, h * 0.13, w * 0.48, h * 0.16)
        ..quadraticBezierTo(w * 0.61, h * 0.13, w * 0.69, h * 0.28)
        ..close();
      c.drawPath(foam, Paint()..color = const Color(0xFFFFFDF9));
      c.drawPath(foam, ink);
      c.drawLine(Offset(w * 0.34, h * 0.34), Offset(w * 0.36, h * 0.63), Paint()..strokeWidth = 2.0..strokeCap = StrokeCap.round..color = Colors.white.withAlpha(155));
    }
  }

  void _paintTea(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.26, h * 0.07);
      void leaf(double cx, double cy, double ang, double sc, Color c1, Color c2) {
        c.save();
        c.translate(cx, cy);
        c.rotate(ang);
        c.scale(sc);
        final Path p = Path()
          ..moveTo(0, h * 0.22)
          ..quadraticBezierTo(-w * 0.22, h * 0.02, 0, -h * 0.26)
          ..quadraticBezierTo(w * 0.22, h * 0.02, 0, h * 0.22)
          ..close();
        c.drawPath(
          p,
          Paint()
            ..shader = LinearGradient(colors: <Color>[c1, c2])
                .createShader(Rect.fromCenter(center: Offset.zero, width: w * 0.44, height: h * 0.50)),
        );
        c.drawPath(p, ink);
        c.drawLine(Offset(0, h * 0.20), Offset(0, -h * 0.20), _ink(w, 0.025));
        c.restore();
      }

      leaf(w * 0.37, h * 0.52, -0.52, 0.95, const Color(0xFF4ADE80), const Color(0xFF15803D));
      leaf(w * 0.63, h * 0.52, 0.52, 0.95, const Color(0xFF22C55E), const Color(0xFF166534));
      leaf(w * 0.50, h * 0.38, 0.0, 0.72, const Color(0xFF86EFAC), const Color(0xFF16A34A));
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.84, w * 0.34, h * 0.08);
      final Rect saucer = Rect.fromCenter(center: Offset(w * 0.50, h * 0.76), width: w * 0.68, height: h * 0.20);
      c.drawOval(saucer, Paint()..color = const Color(0xFFF8FAFC));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.76), width: w * 0.48, height: h * 0.12), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0..color = const Color(0xFFDC2626));
      c.drawOval(saucer, ink);
      c.drawLine(Offset(w * 0.65, h * 0.73), Offset(w * 0.77, h * 0.30), Paint()..strokeWidth = 2.4..strokeCap = StrokeCap.round..color = const Color(0xFF94A3B8));

      final Path glass = Path()
        ..moveTo(w * 0.32, h * 0.22)
        ..cubicTo(w * 0.38, h * 0.42, w * 0.41, h * 0.47, w * 0.33, h * 0.68)
        ..quadraticBezierTo(w * 0.50, h * 0.76, w * 0.67, h * 0.68)
        ..cubicTo(w * 0.59, h * 0.47, w * 0.62, h * 0.42, w * 0.68, h * 0.22)
        ..close();
      c.drawPath(glass, Paint()..color = const Color(0xFFE2E8F0).withAlpha(190));

      final Path tea = Path()
        ..moveTo(w * 0.34, h * 0.31)
        ..cubicTo(w * 0.39, h * 0.45, w * 0.41, h * 0.49, w * 0.35, h * 0.67)
        ..quadraticBezierTo(w * 0.50, h * 0.74, w * 0.65, h * 0.67)
        ..cubicTo(w * 0.59, h * 0.49, w * 0.61, h * 0.45, w * 0.66, h * 0.31)
        ..close();
      c.drawPath(
        tea,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFEF4444), Color(0xFFB91C1C), Color(0xFF7F1D1D)],
          ).createShader(Rect.fromLTWH(w * 0.32, h * 0.30, w * 0.36, h * 0.44)),
      );
      c.drawPath(glass, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.22), width: w * 0.36, height: h * 0.08), Paint()..color = Colors.white.withAlpha(190));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.22), width: w * 0.36, height: h * 0.08), ink);
      c.drawLine(Offset(w * 0.39, h * 0.34), Offset(w * 0.40, h * 0.63), Paint()..strokeWidth = 1.8..strokeCap = StrokeCap.round..color = Colors.white.withAlpha(155));
    } else {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.34, h * 0.08);
      final Paint copper = Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.28, -0.25),
          radius: 0.85,
          colors: <Color>[Color(0xFFFDBA74), Color(0xFFD97706), Color(0xFF9A3412)],
        ).createShader(Rect.fromLTWH(w * 0.18, h * 0.24, w * 0.64, h * 0.58));

      final Path spout = Path()
        ..moveTo(w * 0.30, h * 0.58)
        ..cubicTo(w * 0.14, h * 0.54, w * 0.15, h * 0.32, w * 0.09, h * 0.30)
        ..lineTo(w * 0.15, h * 0.27)
        ..cubicTo(w * 0.22, h * 0.32, w * 0.22, h * 0.46, w * 0.33, h * 0.48)
        ..close();
      c.drawPath(spout, copper);
      c.drawPath(spout, ink);
      c.drawArc(Rect.fromLTWH(w * 0.62, h * 0.34, w * 0.24, h * 0.34), -pi * 0.48, pi * 1.05, false, _ink(w, 0.065));

      final Rect body = Rect.fromCenter(center: Offset(w * 0.50, h * 0.57), width: w * 0.52, height: h * 0.44);
      c.drawOval(body, copper);
      c.drawOval(body, ink);

      final RRect neck = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.35), width: w * 0.30, height: h * 0.10), const Radius.circular(6));
      c.drawRRect(neck, copper);
      c.drawRRect(neck, ink);
      c.drawCircle(Offset(w * 0.50, h * 0.25), w * 0.05, Paint()..color = const Color(0xFFFBBF24));
      c.drawCircle(Offset(w * 0.50, h * 0.25), w * 0.05, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.41, h * 0.52), width: w * 0.10, height: h * 0.20), Paint()..color = Colors.white.withAlpha(110));
    }
  }

  void _paintBakery(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.76, w * 0.34, h * 0.09);
      final Rect bun = Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.66, height: h * 0.44);
      c.drawOval(
        bun,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.2, -0.35),
            colors: <Color>[Color(0xFFFDE68A), Color(0xFFD97706), Color(0xFF92400E)],
          ).createShader(bun),
      );
      c.drawOval(bun, ink);
      for (final Offset s in <Offset>[Offset(w * 0.42, h * 0.46), Offset(w * 0.50, h * 0.43), Offset(w * 0.57, h * 0.48), Offset(w * 0.46, h * 0.53), Offset(w * 0.54, h * 0.55)]) {
        c.drawCircle(s, w * 0.018, Paint()..color = _kInk);
      }
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.76, w * 0.36, h * 0.09);
      Paint segPaint(Rect r) => Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFCD34D), Color(0xFFD97706), Color(0xFF9A3412)],
        ).createShader(r);

      void drawSeg(double cx, double cy, double rw, double rh, double ang) {
        c.save();
        c.translate(cx, cy);
        c.rotate(ang);
        final Rect r = Rect.fromCenter(center: Offset.zero, width: rw, height: rh);
        c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(rw * 0.45)), segPaint(r));
        c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(rw * 0.45)), ink);
        c.restore();
      }

      drawSeg(w * 0.22, h * 0.58, w * 0.20, h * 0.24, -0.65);
      drawSeg(w * 0.78, h * 0.58, w * 0.20, h * 0.24, 0.65);
      drawSeg(w * 0.34, h * 0.47, w * 0.24, h * 0.32, -0.32);
      drawSeg(w * 0.66, h * 0.47, w * 0.24, h * 0.32, 0.32);
      drawSeg(w * 0.50, h * 0.43, w * 0.28, h * 0.38, 0.0);
    } else {
      _floorShadow(c, w * 0.50, h * 0.79, w * 0.36, h * 0.09);
      final Path outer = Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.72, height: h * 0.56));
      final Path hole = Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.32, height: h * 0.23));
      final Path ring = Path.combine(PathOperation.difference, outer, hole);
      c.drawPath(
        ring,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.2, -0.3),
            radius: 0.85,
            colors: <Color>[Color(0xFFF59E0B), Color(0xFFB45309), Color(0xFF78350F)],
          ).createShader(Rect.fromLTWH(w * 0.14, h * 0.24, w * 0.72, h * 0.56)),
      );
      c.drawPath(ring, ink);
      final Paint sesame = Paint()..color = const Color(0xFFFEF3C7);
      for (int i = 0; i < 14; i++) {
        final double a = (i / 14) * pi * 2;
        final Offset p = Offset(w * 0.50 + cos(a) * w * 0.26, h * 0.50 + sin(a) * h * 0.19);
        c.drawOval(Rect.fromCenter(center: p, width: w * 0.045, height: h * 0.025), sesame);
      }
    }
  }

  void _paintPastry(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.26, h * 0.07);
      final Path berry = Path()
        ..moveTo(w * 0.50, h * 0.80)
        ..cubicTo(w * 0.18, h * 0.62, w * 0.20, h * 0.28, w * 0.50, h * 0.30)
        ..cubicTo(w * 0.80, h * 0.28, w * 0.82, h * 0.62, w * 0.50, h * 0.80)
        ..close();
      c.drawPath(
        berry,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.25),
            colors: <Color>[Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFF9F1239)],
          ).createShader(Rect.fromLTWH(w * 0.20, h * 0.26, w * 0.60, h * 0.56)),
      );
      c.drawPath(berry, ink);
      for (final Offset s in <Offset>[Offset(w * 0.40, h * 0.45), Offset(w * 0.58, h * 0.45), Offset(w * 0.50, h * 0.55), Offset(w * 0.42, h * 0.63), Offset(w * 0.57, h * 0.63)]) {
        c.drawCircle(s, w * 0.016, Paint()..color = const Color(0xFFFDE047));
      }
      final Path crown = Path()..moveTo(w * 0.50, h * 0.32)..lineTo(w * 0.32, h * 0.22)..lineTo(w * 0.45, h * 0.24)..lineTo(w * 0.50, h * 0.15)..lineTo(w * 0.55, h * 0.24)..lineTo(w * 0.68, h * 0.22)..close();
      c.drawPath(crown, Paint()..color = const Color(0xFF16A34A));
      c.drawPath(crown, ink);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.35, h * 0.08);
      final Path side = Path()..moveTo(w * 0.20, h * 0.52)..lineTo(w * 0.78, h * 0.42)..lineTo(w * 0.78, h * 0.66)..lineTo(w * 0.20, h * 0.76)..close();
      c.drawPath(side, Paint()..color = const Color(0xFFFDE68A));
      final Path cream = Path()..moveTo(w * 0.20, h * 0.62)..lineTo(w * 0.78, h * 0.52)..lineTo(w * 0.78, h * 0.58)..lineTo(w * 0.20, h * 0.68)..close();
      c.drawPath(cream, Paint()..color = const Color(0xFFFFFDF9));
      c.drawPath(side, ink);
      final Path top = Path()..moveTo(w * 0.20, h * 0.52)..lineTo(w * 0.54, h * 0.30)..lineTo(w * 0.78, h * 0.42)..close();
      c.drawPath(top, Paint()..color = const Color(0xFFFB7185));
      c.drawPath(top, ink);
      c.drawCircle(Offset(w * 0.53, h * 0.28), w * 0.11, Paint()..color = const Color(0xFFE11D48));
      c.drawCircle(Offset(w * 0.53, h * 0.28), w * 0.11, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.53, h * 0.17), width: w * 0.14, height: h * 0.06), Paint()..color = const Color(0xFF16A34A));
    } else {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.36, h * 0.08);
      final RRect base = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.60), width: w * 0.66, height: h * 0.36), const Radius.circular(8));
      c.drawRRect(base, Paint()..color = const Color(0xFFFEF3C7));
      c.drawRRect(base, ink);
      final Path icing = Path()
        ..moveTo(w * 0.17, h * 0.44)
        ..lineTo(w * 0.83, h * 0.44)
        ..lineTo(w * 0.83, h * 0.54)
        ..quadraticBezierTo(w * 0.72, h * 0.62, w * 0.64, h * 0.53)
        ..quadraticBezierTo(w * 0.50, h * 0.64, w * 0.36, h * 0.53)
        ..quadraticBezierTo(w * 0.26, h * 0.62, w * 0.17, h * 0.54)
        ..close();
      c.drawPath(icing, Paint()..color = const Color(0xFFF43F5E));
      c.drawPath(icing, ink);
      for (final double x in <double>[0.32, 0.50, 0.68]) {
        c.drawCircle(Offset(w * x, h * 0.36), w * 0.075, Paint()..color = const Color(0xFFFFFDF9));
        c.drawCircle(Offset(w * x, h * 0.36), w * 0.075, ink);
        c.drawCircle(Offset(w * x, h * 0.29), w * 0.048, Paint()..color = const Color(0xFFE11D48));
      }
    }
  }

  void _paintSweets(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.81, w * 0.32, h * 0.08);
      final Rect r = Rect.fromCircle(center: Offset(w * 0.50, h * 0.50), radius: w * 0.33);
      c.drawCircle(
        Offset(w * 0.50, h * 0.50),
        w * 0.33,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.25),
            colors: <Color>[Color(0xFFFCD34D), Color(0xFFD97706), Color(0xFFB45309)],
          ).createShader(r),
      );
      c.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.33, ink);
      final Paint chip = Paint()..color = const Color(0xFF3E1C0A);
      for (final Offset p in <Offset>[Offset(w * 0.40, h * 0.36), Offset(w * 0.58, h * 0.37), Offset(w * 0.34, h * 0.52), Offset(w * 0.50, h * 0.50), Offset(w * 0.64, h * 0.54), Offset(w * 0.43, h * 0.65), Offset(w * 0.57, h * 0.65)]) {
        c.drawCircle(p, w * 0.040, chip);
      }
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.34, h * 0.08);
      final Path dough = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.53), width: w * 0.70, height: h * 0.56)),
        Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.53), width: w * 0.24, height: h * 0.18)),
      );
      c.drawPath(dough, Paint()..color = const Color(0xFFF59E0B));
      c.drawPath(dough, ink);
      final Path glaze = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.49), width: w * 0.66, height: h * 0.50)),
        Path()..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.51), width: w * 0.26, height: h * 0.20)),
      );
      c.drawPath(glaze, Paint()..color = const Color(0xFF5C2D16));
      c.drawPath(glaze, ink);
      const List<Color> spCols = <Color>[Color(0xFFFDE047), Color(0xFFFB7185), Color(0xFF38BDF8), Color(0xFFFFFFFF)];
      for (int i = 0; i < 10; i++) {
        final double a = (i / 10) * pi * 2;
        c.drawCircle(Offset(w * 0.50 + cos(a) * w * 0.23, h * 0.48 + sin(a) * h * 0.17), w * 0.022, Paint()..color = spCols[i % spCols.length]);
      }
    } else {
      _floorShadow(c, w * 0.50, h * 0.81, w * 0.34, h * 0.08);
      final RRect box = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.66, height: h * 0.52), const Radius.circular(10));
      c.drawRRect(box, Paint()..color = const Color(0xFFBE123C));
      c.drawRRect(box, ink);
      c.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.12, height: h * 0.52), Paint()..color = const Color(0xFFFBBF24));
      c.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.66, height: h * 0.12), Paint()..color = const Color(0xFFFBBF24));
      c.drawCircle(Offset(w * 0.43, h * 0.47), w * 0.08, Paint()..color = const Color(0xFFFDE047));
      c.drawCircle(Offset(w * 0.57, h * 0.47), w * 0.08, Paint()..color = const Color(0xFFFDE047));
      c.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.05, Paint()..color = const Color(0xFFD97706));
    }
  }

  void _paintIceCream(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.30, h * 0.07);
      final Path stems = Path()
        ..moveTo(w * 0.36, h * 0.55)..quadraticBezierTo(w * 0.45, h * 0.24, w * 0.54, h * 0.18)
        ..moveTo(w * 0.64, h * 0.58)..quadraticBezierTo(w * 0.60, h * 0.30, w * 0.54, h * 0.18);
      c.drawPath(stems, _ink(w, 0.042)..color = const Color(0xFF15803D));
      for (final Offset ch in <Offset>[Offset(w * 0.35, h * 0.64), Offset(w * 0.64, h * 0.66)]) {
        c.drawCircle(ch, w * 0.16, Paint()..color = const Color(0xFFE11D48));
        c.drawCircle(ch, w * 0.16, ink);
        c.drawCircle(ch + Offset(-w * 0.05, -h * 0.05), w * 0.04, Paint()..color = Colors.white.withAlpha(185));
      }
    } else if (stg == 2) {
      _floorShadow(c, w * 0.46, h * 0.85, w * 0.22, h * 0.06);
      c.save();
      c.translate(w * 0.50, h * 0.54);
      c.rotate(0.28);
      final Path cone = Path()..moveTo(-w * 0.18, -h * 0.04)..lineTo(w * 0.18, -h * 0.04)..lineTo(0, h * 0.36)..close();
      c.drawPath(cone, Paint()..color = const Color(0xFFD97706));
      c.drawPath(cone, ink);
      c.drawCircle(Offset(-w * 0.09, -h * 0.11), w * 0.13, Paint()..color = const Color(0xFFFEF3C7));
      c.drawCircle(Offset(-w * 0.09, -h * 0.11), w * 0.13, ink);
      c.drawCircle(Offset(w * 0.10, -h * 0.10), w * 0.13, Paint()..color = const Color(0xFFFB7185));
      c.drawCircle(Offset(w * 0.10, -h * 0.10), w * 0.13, ink);
      c.drawCircle(Offset(0, -h * 0.23), w * 0.135, Paint()..color = const Color(0xFF5C2D16));
      c.drawCircle(Offset(0, -h * 0.23), w * 0.135, ink);
      c.restore();
    } else {
      _floorShadow(c, w * 0.50, h * 0.85, w * 0.26, h * 0.06);
      c.drawCircle(Offset(w * 0.38, h * 0.38), w * 0.14, Paint()..color = const Color(0xFFFB7185));
      c.drawCircle(Offset(w * 0.38, h * 0.38), w * 0.14, ink);
      c.drawCircle(Offset(w * 0.62, h * 0.38), w * 0.14, Paint()..color = const Color(0xFFFEF3C7));
      c.drawCircle(Offset(w * 0.62, h * 0.38), w * 0.14, ink);
      c.drawCircle(Offset(w * 0.50, h * 0.28), w * 0.14, Paint()..color = const Color(0xFF78350F));
      c.drawCircle(Offset(w * 0.50, h * 0.28), w * 0.14, ink);
      c.drawCircle(Offset(w * 0.50, h * 0.15), w * 0.055, Paint()..color = const Color(0xFFE11D48));
      final Path bowl = Path()
        ..moveTo(w * 0.22, h * 0.44)
        ..lineTo(w * 0.78, h * 0.44)
        ..quadraticBezierTo(w * 0.72, h * 0.70, w * 0.50, h * 0.70)
        ..quadraticBezierTo(w * 0.28, h * 0.70, w * 0.22, h * 0.44)
        ..close();
      c.drawPath(bowl, Paint()..color = const Color(0xFFBAE6FD).withAlpha(215));
      c.drawPath(bowl, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.80), width: w * 0.34, height: h * 0.08), Paint()..color = const Color(0xFF93C5FD));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.80), width: w * 0.34, height: h * 0.08), ink);
    }
  }

  void _paintSherbet(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.79, w * 0.32, h * 0.08);
      void nut(double cx, double cy, double ang) {
        c.save();
        c.translate(cx, cy);
        c.rotate(ang);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.26, height: h * 0.38), Paint()..color = const Color(0xFF65A30D));
        c.drawPath(Path()..moveTo(0, h * 0.20)..quadraticBezierTo(-w * 0.20, 0, -w * 0.04, -h * 0.20)..quadraticBezierTo(-w * 0.08, 0, 0, h * 0.20), Paint()..color = const Color(0xFFFDE68A));
        c.drawPath(Path()..moveTo(0, h * 0.20)..quadraticBezierTo(w * 0.20, 0, w * 0.04, -h * 0.20)..quadraticBezierTo(w * 0.08, 0, 0, h * 0.20), Paint()..color = const Color(0xFFEAB308));
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.30, height: h * 0.40), ink);
        c.restore();
      }

      nut(w * 0.37, h * 0.54, -0.35);
      nut(w * 0.63, h * 0.52, 0.38);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.36, h * 0.09);
      final Path leftSide = Path()..moveTo(w * 0.16, h * 0.46)..lineTo(w * 0.50, h * 0.62)..lineTo(w * 0.50, h * 0.76)..lineTo(w * 0.16, h * 0.60)..close();
      final Path rightSide = Path()..moveTo(w * 0.84, h * 0.46)..lineTo(w * 0.50, h * 0.62)..lineTo(w * 0.50, h * 0.76)..lineTo(w * 0.84, h * 0.60)..close();
      c.drawPath(leftSide, Paint()..color = const Color(0xFFD97706));
      c.drawPath(rightSide, Paint()..color = const Color(0xFFB45309));
      c.drawLine(Offset(w * 0.18, h * 0.54), Offset(w * 0.50, h * 0.69), Paint()..strokeWidth = 3.2..color = const Color(0xFF65A30D));
      c.drawLine(Offset(w * 0.82, h * 0.54), Offset(w * 0.50, h * 0.69), Paint()..strokeWidth = 3.2..color = const Color(0xFF4D7C0F));
      c.drawPath(leftSide, ink);
      c.drawPath(rightSide, ink);
      final Path top = Path()..moveTo(w * 0.50, h * 0.28)..lineTo(w * 0.84, h * 0.46)..lineTo(w * 0.50, h * 0.62)..lineTo(w * 0.16, h * 0.46)..close();
      c.drawPath(top, Paint()..color = const Color(0xFFFBBF24));
      c.drawPath(top, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.45), width: w * 0.22, height: h * 0.11), Paint()..color = const Color(0xFF65A30D));
    } else {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.36, h * 0.09);
      final Path leftSide = Path()..moveTo(w * 0.16, h * 0.48)..lineTo(w * 0.50, h * 0.64)..lineTo(w * 0.50, h * 0.74)..lineTo(w * 0.16, h * 0.58)..close();
      final Path rightSide = Path()..moveTo(w * 0.84, h * 0.48)..lineTo(w * 0.50, h * 0.64)..lineTo(w * 0.50, h * 0.74)..lineTo(w * 0.84, h * 0.58)..close();
      c.drawPath(leftSide, Paint()..color = const Color(0xFFD97706));
      c.drawPath(rightSide, Paint()..color = const Color(0xFFB45309));
      c.drawPath(leftSide, ink);
      c.drawPath(rightSide, ink);
      final Path top = Path()..moveTo(w * 0.50, h * 0.30)..lineTo(w * 0.84, h * 0.48)..lineTo(w * 0.50, h * 0.64)..lineTo(w * 0.16, h * 0.48)..close();
      c.drawPath(
        top,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFF59E0B), Color(0xFFD97706)],
          ).createShader(Rect.fromLTWH(w * 0.16, h * 0.30, w * 0.68, h * 0.34)),
      );
      c.drawPath(top, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.47), width: w * 0.28, height: h * 0.14), Paint()..color = const Color(0xFF65A30D));
    }
  }

  void _paintWaffle(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.30, h * 0.08);
      final RRect comb = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.58, height: h * 0.48), const Radius.circular(12));
      c.drawRRect(comb, Paint()..color = const Color(0xFFF59E0B));
      c.drawRRect(comb, ink);
      for (final Offset hc in <Offset>[Offset(w * 0.38, h * 0.44), Offset(w * 0.54, h * 0.44), Offset(w * 0.46, h * 0.58), Offset(w * 0.62, h * 0.58)]) {
        c.drawCircle(hc, w * 0.065, Paint()..color = const Color(0xFFB45309));
      }
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.81, w * 0.34, h * 0.08);
      for (int i = 2; i >= 0; i--) {
        final double dy = h * (0.44 + i * 0.10);
        final Rect r = Rect.fromCenter(center: Offset(w * 0.50, dy), width: w * 0.66, height: h * 0.24);
        c.drawOval(r, Paint()..color = i.isEven ? const Color(0xFFF59E0B) : const Color(0xFFD97706));
        c.drawOval(r, ink);
      }
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.40), width: w * 0.18, height: h * 0.11), const Radius.circular(3)), Paint()..color = const Color(0xFFFEF08A));
    } else {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.36, h * 0.08);
      final Path base = Path()..moveTo(w * 0.50, h * 0.26)..lineTo(w * 0.84, h * 0.48)..lineTo(w * 0.50, h * 0.72)..lineTo(w * 0.16, h * 0.48)..close();
      c.drawPath(base, Paint()..color = const Color(0xFFF59E0B));
      c.drawPath(base, ink);
      final Paint grid = _ink(w, 0.032)..color = const Color(0xFF92400E);
      c.drawLine(Offset(w * 0.33, h * 0.37), Offset(w * 0.67, h * 0.60), grid);
      c.drawLine(Offset(w * 0.25, h * 0.43), Offset(w * 0.58, h * 0.66), grid);
      c.drawLine(Offset(w * 0.42, h * 0.32), Offset(w * 0.75, h * 0.54), grid);
      c.drawLine(Offset(w * 0.67, h * 0.37), Offset(w * 0.33, h * 0.60), grid);
      c.drawLine(Offset(w * 0.58, h * 0.32), Offset(w * 0.25, h * 0.54), grid);
      c.drawLine(Offset(w * 0.75, h * 0.43), Offset(w * 0.42, h * 0.66), grid);
    }
  }

  void _paintJuiceBar(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.30, h * 0.07);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.31, Paint()..color = const Color(0xFFF97316));
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.25, Paint()..color = const Color(0xFFFED7AA));
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.21, Paint()..color = const Color(0xFFFB923C));
      for (int i = 0; i < 6; i++) {
        final double a = (i / 6) * pi;
        c.drawLine(Offset(w * 0.50 + cos(a) * w * 0.21, h * 0.52 + sin(a) * h * 0.21), Offset(w * 0.50 - cos(a) * w * 0.21, h * 0.52 - sin(a) * h * 0.21), Paint()..strokeWidth = 1.4..color = const Color(0xFFFFF7ED));
      }
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.31, ink);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.84, w * 0.24, h * 0.06);
      c.drawLine(Offset(w * 0.56, h * 0.34), Offset(w * 0.68, h * 0.14), _ink(w, 0.045)..color = const Color(0xFFEF4444));
      final Path cup = Path()..moveTo(w * 0.30, h * 0.26)..lineTo(w * 0.70, h * 0.26)..lineTo(w * 0.64, h * 0.78)..lineTo(w * 0.36, h * 0.78)..close();
      c.drawPath(cup, Paint()..color = const Color(0xFFFB923C));
      c.drawPath(cup, ink);
      c.drawCircle(Offset(w * 0.31, h * 0.27), w * 0.10, Paint()..color = const Color(0xFFF97316));
      c.drawCircle(Offset(w * 0.31, h * 0.27), w * 0.10, ink);
    } else {
      _floorShadow(c, w * 0.48, h * 0.84, w * 0.28, h * 0.07);
      c.drawArc(Rect.fromLTWH(w * 0.62, h * 0.32, w * 0.20, h * 0.34), -pi * 0.48, pi, false, ink);
      final Path jug = Path()
        ..moveTo(w * 0.32, h * 0.22)
        ..lineTo(w * 0.64, h * 0.22)
        ..quadraticBezierTo(w * 0.74, h * 0.56, w * 0.64, h * 0.78)
        ..lineTo(w * 0.32, h * 0.78)
        ..quadraticBezierTo(w * 0.22, h * 0.56, w * 0.32, h * 0.22)
        ..close();
      c.drawPath(
        jug,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFDE047), Color(0xFFF97316), Color(0xFFE11D48)],
          ).createShader(Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.48, h * 0.56)),
      );
      c.drawPath(jug, ink);
    }
  }

  void _paintBistro(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.34, h * 0.08);
      final Path top = Path()..moveTo(w * 0.20, h * 0.52)..lineTo(w * 0.62, h * 0.28)..lineTo(w * 0.82, h * 0.48)..close();
      final Path side = Path()..moveTo(w * 0.20, h * 0.52)..lineTo(w * 0.82, h * 0.48)..lineTo(w * 0.82, h * 0.70)..lineTo(w * 0.20, h * 0.74)..close();
      c.drawPath(top, Paint()..color = const Color(0xFFFEF08A));
      c.drawPath(side, Paint()..color = const Color(0xFFFACC15));
      c.drawCircle(Offset(w * 0.44, h * 0.61), w * 0.055, Paint()..color = const Color(0xFFCA8A04));
      c.drawCircle(Offset(w * 0.66, h * 0.59), w * 0.045, Paint()..color = const Color(0xFFCA8A04));
      c.drawPath(top, ink);
      c.drawPath(side, ink);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.35, h * 0.08);
      final RRect bread = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.66, height: h * 0.48), const Radius.circular(10));
      c.drawRRect(bread, Paint()..color = const Color(0xFFD97706));
      c.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.56), width: w * 0.68, height: h * 0.08), Paint()..color = const Color(0xFFFACC15));
      c.drawRRect(bread, ink);
      for (final double x in <double>[0.32, 0.44, 0.56, 0.68]) {
        c.drawLine(Offset(w * (x - 0.05), h * 0.34), Offset(w * (x + 0.03), h * 0.48), _ink(w, 0.030)..color = const Color(0xFF78350F));
      }
    } else {
      _floorShadow(c, w * 0.50, h * 0.83, w * 0.36, h * 0.08);
      final RRect botBun = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.70), width: w * 0.68, height: h * 0.14), const Radius.circular(8));
      c.drawRRect(botBun, Paint()..color = const Color(0xFFD97706));
      c.drawRRect(botBun, ink);
      final RRect patty = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.59), width: w * 0.72, height: h * 0.13), const Radius.circular(7));
      c.drawRRect(patty, Paint()..color = const Color(0xFF5C2D16));
      c.drawRRect(patty, ink);
      c.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.51), width: w * 0.68, height: h * 0.06), Paint()..color = const Color(0xFFFACC15));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.47), width: w * 0.72, height: h * 0.09), Paint()..color = const Color(0xFF22C55E));
      final Path topBun = Path()
        ..moveTo(w * 0.16, h * 0.45)
        ..quadraticBezierTo(w * 0.18, h * 0.18, w * 0.50, h * 0.18)
        ..quadraticBezierTo(w * 0.82, h * 0.18, w * 0.84, h * 0.45)
        ..close();
      c.drawPath(topBun, Paint()..color = const Color(0xFFF59E0B));
      c.drawPath(topBun, ink);
      for (final Offset s in <Offset>[Offset(w * 0.38, h * 0.28), Offset(w * 0.50, h * 0.25), Offset(w * 0.62, h * 0.29), Offset(w * 0.46, h * 0.34)]) {
        c.drawCircle(s, w * 0.017, Paint()..color = const Color(0xFFFEF3C7));
      }
    }
  }

  void _paintSushi(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.28, h * 0.07);
      final Path outer = Path()
        ..moveTo(w * 0.50, h * 0.18)
        ..cubicTo(w * 0.74, h * 0.22, w * 0.80, h * 0.76, w * 0.50, h * 0.80)
        ..cubicTo(w * 0.20, h * 0.76, w * 0.26, h * 0.22, w * 0.50, h * 0.18)
        ..close();
      c.drawPath(outer, Paint()..color = const Color(0xFF166534));
      c.save();
      c.translate(w * 0.50, h * 0.50);
      c.scale(0.82);
      c.translate(-w * 0.50, -h * 0.50);
      c.drawPath(outer, Paint()..color = const Color(0xFFBEF264));
      c.restore();
      c.drawPath(outer, ink);
      c.drawCircle(Offset(w * 0.50, h * 0.57), w * 0.14, Paint()..color = const Color(0xFF78350F));
      c.drawCircle(Offset(w * 0.50, h * 0.57), w * 0.14, ink);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.50, h * 0.80, w * 0.32, h * 0.08);
      final RRect cyl = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.62, height: h * 0.44), const Radius.circular(14));
      c.drawRRect(cyl, Paint()..color = const Color(0xFF1E293B));
      c.drawRRect(cyl, ink);
      final Rect top = Rect.fromCenter(center: Offset(w * 0.50, h * 0.38), width: w * 0.62, height: h * 0.26);
      c.drawOval(top, Paint()..color = const Color(0xFFF8FAFC));
      c.drawOval(top, ink);
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.46, h * 0.38), width: w * 0.22, height: h * 0.10), Paint()..color = const Color(0xFFFB7185));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.58, h * 0.39), width: w * 0.14, height: h * 0.08), Paint()..color = const Color(0xFF4ADE80));
    } else {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.38, h * 0.08);
      final RRect tray = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, h * 0.60), width: w * 0.74, height: h * 0.34), const Radius.circular(8));
      c.drawRRect(tray, Paint()..color = const Color(0xFF7F1D1D));
      c.drawRRect(tray, ink);
      for (final double x in <double>[0.36, 0.60]) {
        c.drawCircle(Offset(w * x, h * 0.54), w * 0.13, Paint()..color = const Color(0xFF1E293B));
        c.drawCircle(Offset(w * x, h * 0.54), w * 0.10, Paint()..color = const Color(0xFFF8FAFC));
        c.drawCircle(Offset(w * x, h * 0.54), w * 0.05, Paint()..color = const Color(0xFFFB7185));
        c.drawCircle(Offset(w * x, h * 0.54), w * 0.13, ink);
      }
      c.drawLine(Offset(w * 0.22, h * 0.30), Offset(w * 0.78, h * 0.24), _ink(w, 0.032)..color = const Color(0xFFB45309));
      c.drawLine(Offset(w * 0.22, h * 0.36), Offset(w * 0.78, h * 0.31), _ink(w, 0.032)..color = const Color(0xFFB45309));
    }
  }

  void _paintPizza(Canvas c, double w, double h, int stg) {
    final Paint ink = _ink(w);
    if (stg == 1) {
      _floorShadow(c, w * 0.50, h * 0.81, w * 0.30, h * 0.08);
      final Rect r = Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.62, height: h * 0.54);
      c.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.25),
            colors: <Color>[Color(0xFFF87171), Color(0xFFDC2626), Color(0xFF991B1B)],
          ).createShader(r),
      );
      c.drawOval(r, ink);
      final Path calyx = Path()..moveTo(w * 0.50, h * 0.30)..lineTo(w * 0.38, h * 0.23)..lineTo(w * 0.47, h * 0.25)..lineTo(w * 0.50, h * 0.17)..lineTo(w * 0.53, h * 0.25)..lineTo(w * 0.62, h * 0.23)..close();
      c.drawPath(calyx, Paint()..color = const Color(0xFF15803D));
      c.drawPath(calyx, ink);
    } else if (stg == 2) {
      _floorShadow(c, w * 0.48, h * 0.81, w * 0.34, h * 0.08);
      final Path crust = Path()..moveTo(w * 0.54, h * 0.20)..quadraticBezierTo(w * 0.76, h * 0.28, w * 0.84, h * 0.48)..lineTo(w * 0.20, h * 0.76)..close();
      c.drawPath(crust, Paint()..color = const Color(0xFFD97706));
      c.drawPath(crust, ink);
      final Path cheese = Path()..moveTo(w * 0.49, h * 0.27)..quadraticBezierTo(w * 0.68, h * 0.34, w * 0.74, h * 0.50)..lineTo(w * 0.20, h * 0.76)..close();
      c.drawPath(cheese, Paint()..color = const Color(0xFFFACC15));
      c.drawPath(cheese, ink);
      for (final Offset pep in <Offset>[Offset(w * 0.50, h * 0.45), Offset(w * 0.58, h * 0.55), Offset(w * 0.39, h * 0.60)]) {
        c.drawCircle(pep, w * 0.062, Paint()..color = const Color(0xFFDC2626));
        c.drawCircle(pep, w * 0.062, _ink(w, 0.024));
      }
    } else {
      _floorShadow(c, w * 0.50, h * 0.82, w * 0.34, h * 0.08);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.34, Paint()..color = const Color(0xFFD97706));
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.34, ink);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.28, Paint()..color = const Color(0xFFFACC15));
      for (int i = 0; i < 6; i++) {
        final double a = (i / 6) * pi * 2 + 0.2;
        c.drawCircle(Offset(w * 0.50 + cos(a) * w * 0.16, h * 0.52 + sin(a) * h * 0.16), w * 0.052, Paint()..color = const Color(0xFFDC2626));
      }
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.04, Paint()..color = const Color(0xFF15803D));
    }
  }

  @override
  bool shouldRepaint(covariant CafeIconPainter oldDelegate) =>
      oldDelegate.familyId != familyId || oldDelegate.stage != stage;
}