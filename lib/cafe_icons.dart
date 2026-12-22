import 'dart:math';
import 'package:flutter/material.dart';

class CafeIconPainter extends CustomPainter {
  final int familyId;
  final int stage;

  const CafeIconPainter({required this.familyId, required this.stage});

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
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (stg == 1) {
      void drawBean(double cx, double cy, double angle, Color col) {
        c.save();
        c.translate(cx, cy);
        c.rotate(angle);
        fill.color = col;
        c.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.36,
            height: h * 0.50,
          ),
          fill,
        );
        stroke
          ..color = const Color(0xFF291205)
          ..strokeWidth = w * 0.045;
        final Path crease = Path()
          ..moveTo(0, -h * 0.20)
          ..quadraticBezierTo(w * 0.06, 0, -w * 0.02, h * 0.20);
        c.drawPath(crease, stroke);
        c.restore();
      }

      drawBean(w * 0.37, h * 0.54, -0.35, const Color(0xFF5C2C12));
      drawBean(w * 0.64, h * 0.48, 0.32, const Color(0xFF78350F));
    } else if (stg == 2) {
      fill.color = const Color(0xFFD6D3D1);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.48, h * 0.78),
          width: w * 0.76,
          height: h * 0.18,
        ),
        fill,
      );
      stroke
        ..color = const Color(0xFF78716C)
        ..strokeWidth = w * 0.07;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.77, h * 0.54),
          width: w * 0.20,
          height: h * 0.22,
        ),
        stroke,
      );
      fill.color = Colors.white;
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w * 0.22, h * 0.36, w * 0.52, h * 0.40),
          bottomLeft: Radius.circular(w * 0.22),
          bottomRight: Radius.circular(w * 0.22),
          topLeft: Radius.circular(w * 0.05),
          topRight: Radius.circular(w * 0.05),
        ),
        fill,
      );
      fill.color = const Color(0xFF451A03);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.48, h * 0.38),
          width: w * 0.44,
          height: h * 0.13,
        ),
        fill,
      );
    } else {
      stroke
        ..color = const Color(0xFFB45309)
        ..strokeWidth = w * 0.08;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.80, h * 0.55),
          width: w * 0.22,
          height: h * 0.28,
        ),
        stroke,
      );
      fill.color = const Color(0xFFD97706);
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w * 0.16, h * 0.28, w * 0.60, h * 0.54),
          bottomLeft: Radius.circular(w * 0.24),
          bottomRight: Radius.circular(w * 0.24),
          topLeft: Radius.circular(w * 0.08),
          topRight: Radius.circular(w * 0.08),
        ),
        fill,
      );
      fill.color = const Color(0xFF92400E);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.46, h * 0.31),
          width: w * 0.54,
          height: h * 0.19,
        ),
        fill,
      );
      fill.color = const Color(0xFFFFFBEB);
      c.drawCircle(Offset(w * 0.41, h * 0.30), w * 0.065, fill);
      c.drawCircle(Offset(w * 0.51, h * 0.30), w * 0.065, fill);
      final Path tip = Path()
        ..moveTo(w * 0.35, h * 0.31)
        ..lineTo(w * 0.57, h * 0.31)
        ..lineTo(w * 0.46, h * 0.39)
        ..close();
      c.drawPath(tip, fill);
    }
  }

  void _paintTea(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (stg == 1) {
      void leaf(double cx, double cy, double ang, Color col) {
        c.save();
        c.translate(cx, cy);
        c.rotate(ang);
        fill.color = col;
        final Path p = Path()
          ..moveTo(0, -h * 0.28)
          ..quadraticBezierTo(w * 0.22, -h * 0.05, 0, h * 0.26)
          ..quadraticBezierTo(-w * 0.22, -h * 0.05, 0, -h * 0.28);
        c.drawPath(p, fill);
        c.restore();
      }

      leaf(w * 0.38, h * 0.52, -0.45, const Color(0xFF16A34A));
      leaf(w * 0.62, h * 0.50, 0.42, const Color(0xFF22C55E));
      stroke
        ..color = const Color(0xFF14532D)
        ..strokeWidth = w * 0.05;
      c.drawLine(Offset(w * 0.50, h * 0.66), Offset(w * 0.50, h * 0.84), stroke);
    } else if (stg == 2) {
      fill.color = const Color(0xFFDC2626);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.82),
          width: w * 0.72,
          height: h * 0.16,
        ),
        fill,
      );
      fill.color = Colors.white;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.81),
          width: w * 0.46,
          height: h * 0.09,
        ),
        fill,
      );

      final Path glass = Path()
        ..moveTo(w * 0.30, h * 0.22)
        ..quadraticBezierTo(w * 0.40, h * 0.48, w * 0.33, h * 0.76)
        ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.67, h * 0.76)
        ..quadraticBezierTo(w * 0.60, h * 0.48, w * 0.70, h * 0.22)
        ..close();
      fill.color = const Color(0xFFB91C1C);
      c.drawPath(glass, fill);

      stroke
        ..color = Colors.white.withAlpha(210)
        ..strokeWidth = w * 0.045;
      c.drawPath(glass, stroke);
    } else {
      stroke
        ..color = const Color(0xFFB91C1C)
        ..strokeWidth = w * 0.075;
      final Path spout = Path()
        ..moveTo(w * 0.25, h * 0.58)
        ..quadraticBezierTo(w * 0.10, h * 0.48, w * 0.14, h * 0.34);
      c.drawPath(spout, stroke);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.80, h * 0.56),
          width: w * 0.20,
          height: h * 0.28,
        ),
        stroke,
      );

      fill.color = const Color(0xFFFFF1F2);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.60),
          width: w * 0.58,
          height: h * 0.46,
        ),
        fill,
      );
      stroke
        ..color = const Color(0xFFE11D48)
        ..strokeWidth = w * 0.045;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.60),
          width: w * 0.58,
          height: h * 0.46,
        ),
        stroke,
      );
      fill.color = const Color(0xFFE11D48);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.36),
          width: w * 0.34,
          height: h * 0.11,
        ),
        fill,
      );
      c.drawCircle(Offset(w * 0.50, h * 0.27), w * 0.06, fill);
      c.drawCircle(Offset(w * 0.50, h * 0.60), w * 0.07, fill);
    }
  }

  void _paintBakery(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (stg == 1) {
      fill.color = const Color(0xFFD97706);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.56),
          width: w * 0.72,
          height: h * 0.52,
        ),
        fill,
      );
      fill.color = const Color(0xFFF59E0B);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.48, h * 0.48),
          width: w * 0.50,
          height: h * 0.26,
        ),
        fill,
      );
      fill.color = const Color(0xFF292524);
      for (final Offset pt in [
        Offset(w * 0.40, h * 0.46),
        Offset(w * 0.52, h * 0.43),
        Offset(w * 0.58, h * 0.51),
        Offset(w * 0.45, h * 0.54),
      ]) {
        c.drawCircle(pt, w * 0.025, fill);
      }
    } else if (stg == 2) {
      fill.color = const Color(0xFFB45309);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.24, h * 0.58),
          width: w * 0.24,
          height: h * 0.30,
        ),
        fill,
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.76, h * 0.58),
          width: w * 0.24,
          height: h * 0.30,
        ),
        fill,
      );
      fill.color = const Color(0xFFD97706);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.36, h * 0.48),
          width: w * 0.30,
          height: h * 0.38,
        ),
        fill,
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.64, h * 0.48),
          width: w * 0.30,
          height: h * 0.38,
        ),
        fill,
      );
      fill.color = const Color(0xFFF59E0B);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.44),
          width: w * 0.34,
          height: h * 0.44,
        ),
        fill,
      );
    } else {
      stroke
        ..color = const Color(0xFFB45309)
        ..strokeWidth = w * 0.21;
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.28, stroke);
      stroke
        ..color = const Color(0xFFD97706)
        ..strokeWidth = w * 0.16;
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.28, stroke);

      fill.color = const Color(0xFFFEF3C7);
      for (int i = 0; i < 12; i++) {
        final double a = i * pi / 6;
        c.drawCircle(
          Offset(w * 0.50 + cos(a) * w * 0.28, h * 0.52 + sin(a) * w * 0.28),
          w * 0.026,
          fill,
        );
      }
    }
  }

  void _paintPastry(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;

    if (stg == 1) {
      fill.color = const Color(0xFFE11D48);
      final Path berry = Path()
        ..moveTo(w * 0.50, h * 0.84)
        ..quadraticBezierTo(w * 0.16, h * 0.56, w * 0.26, h * 0.34)
        ..quadraticBezierTo(w * 0.50, h * 0.24, w * 0.74, h * 0.34)
        ..quadraticBezierTo(w * 0.84, h * 0.56, w * 0.50, h * 0.84);
      c.drawPath(berry, fill);

      fill.color = const Color(0xFF16A34A);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.27),
          width: w * 0.42,
          height: h * 0.14,
        ),
        fill,
      );
      fill.color = const Color(0xFFFDE047);
      for (final Offset s in [
        Offset(w * 0.40, h * 0.46),
        Offset(w * 0.58, h * 0.46),
        Offset(w * 0.50, h * 0.58),
        Offset(w * 0.44, h * 0.68),
        Offset(w * 0.56, h * 0.66),
      ]) {
        c.drawCircle(s, w * 0.022, fill);
      }
    } else if (stg == 2) {
      fill.color = const Color(0xFFFDE68A);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.44, w * 0.64, h * 0.34),
          Radius.circular(w * 0.07),
        ),
        fill,
      );
      fill.color = const Color(0xFFF43F5E);
      c.drawRect(Rect.fromLTWH(w * 0.18, h * 0.58, w * 0.64, h * 0.08), fill);
      fill.color = Colors.white;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.36, w * 0.68, h * 0.13),
          Radius.circular(w * 0.06),
        ),
        fill,
      );
      fill.color = const Color(0xFFE11D48);
      c.drawCircle(Offset(w * 0.50, h * 0.28), w * 0.11, fill);
    } else {
      fill.color = const Color(0xFFFB7185);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.52, w * 0.72, h * 0.30),
          Radius.circular(w * 0.08),
        ),
        fill,
      );
      fill.color = const Color(0xFFF43F5E);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, h * 0.30, w * 0.52, h * 0.25),
          Radius.circular(w * 0.07),
        ),
        fill,
      );
      fill.color = Colors.white;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.50, w * 0.72, h * 0.09),
          Radius.circular(w * 0.04),
        ),
        fill,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, h * 0.29, w * 0.52, h * 0.08),
          Radius.circular(w * 0.04),
        ),
        fill,
      );
      fill.color = const Color(0xFFBE123C);
      c.drawCircle(Offset(w * 0.37, h * 0.23), w * 0.065, fill);
      c.drawCircle(Offset(w * 0.50, h * 0.21), w * 0.075, fill);
      c.drawCircle(Offset(w * 0.63, h * 0.23), w * 0.065, fill);
    }
  }

  void _paintSweets(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()..style = PaintingStyle.stroke;

    if (stg == 1) {
      fill.color = const Color(0xFFD97706);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.34, fill);
      fill.color = const Color(0xFF451A03);
      for (final Offset ch in [
        Offset(w * 0.38, h * 0.42),
        Offset(w * 0.58, h * 0.40),
        Offset(w * 0.48, h * 0.54),
        Offset(w * 0.36, h * 0.60),
        Offset(w * 0.60, h * 0.58),
      ]) {
        c.drawCircle(ch, w * 0.048, fill);
      }
    } else if (stg == 2) {
      stroke
        ..color = const Color(0xFFD97706)
        ..strokeWidth = w * 0.23;
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.26, stroke);
      stroke
        ..color = const Color(0xFFA855F7)
        ..strokeWidth = w * 0.17;
      c.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.26, stroke);
      fill.color = const Color(0xFFFDE047);
      c.drawCircle(Offset(w * 0.34, h * 0.36), w * 0.03, fill);
      c.drawCircle(Offset(w * 0.66, h * 0.38), w * 0.03, fill);
      fill.color = Colors.white;
      c.drawCircle(Offset(w * 0.64, h * 0.64), w * 0.03, fill);
      c.drawCircle(Offset(w * 0.36, h * 0.65), w * 0.03, fill);
    } else {
      fill.color = const Color(0xFF6D28D9);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.24, w * 0.64, h * 0.58),
          Radius.circular(w * 0.11),
        ),
        fill,
      );
      fill.color = const Color(0xFFFBBF24);
      c.drawRect(Rect.fromLTWH(w * 0.45, h * 0.24, w * 0.10, h * 0.58), fill);
      c.drawRect(Rect.fromLTWH(w * 0.18, h * 0.48, w * 0.64, h * 0.10), fill);
      c.drawCircle(Offset(w * 0.43, h * 0.46), w * 0.08, fill);
      c.drawCircle(Offset(w * 0.57, h * 0.46), w * 0.08, fill);
    }
  }

  void _paintIceCream(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (stg == 1) {
      stroke
        ..color = const Color(0xFF15803D)
        ..strokeWidth = w * 0.055;
      final Path stems = Path()
        ..moveTo(w * 0.34, h * 0.62)
        ..quadraticBezierTo(w * 0.44, h * 0.32, w * 0.54, h * 0.22)
        ..quadraticBezierTo(w * 0.62, h * 0.36, w * 0.66, h * 0.62);
      c.drawPath(stems, stroke);

      fill.color = const Color(0xFFDC2626);
      c.drawCircle(Offset(w * 0.33, h * 0.66), w * 0.16, fill);
      c.drawCircle(Offset(w * 0.67, h * 0.66), w * 0.16, fill);
      fill.color = Colors.white.withAlpha(180);
      c.drawCircle(Offset(w * 0.29, h * 0.61), w * 0.04, fill);
      c.drawCircle(Offset(w * 0.63, h * 0.61), w * 0.04, fill);
    } else if (stg == 2) {
      fill.color = const Color(0xFFD97706);
      final Path cone = Path()
        ..moveTo(w * 0.30, h * 0.48)
        ..lineTo(w * 0.70, h * 0.48)
        ..lineTo(w * 0.50, h * 0.88)
        ..close();
      c.drawPath(cone, fill);
      fill.color = const Color(0xFF38BDF8);
      c.drawCircle(Offset(w * 0.38, h * 0.42), w * 0.16, fill);
      fill.color = const Color(0xFFF472B6);
      c.drawCircle(Offset(w * 0.62, h * 0.42), w * 0.16, fill);
      fill.color = const Color(0xFFFEF08A);
      c.drawCircle(Offset(w * 0.50, h * 0.30), w * 0.16, fill);
    } else {
      fill.color = const Color(0xFF0284C7);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.83),
          width: w * 0.46,
          height: h * 0.11,
        ),
        fill,
      );
      c.drawRect(Rect.fromLTWH(w * 0.46, h * 0.66, w * 0.08, h * 0.17), fill);
      fill.color = const Color(0xFF7DD3FC);
      final Path bowl = Path()
        ..moveTo(w * 0.20, h * 0.44)
        ..lineTo(w * 0.80, h * 0.44)
        ..quadraticBezierTo(w * 0.72, h * 0.70, w * 0.50, h * 0.70)
        ..quadraticBezierTo(w * 0.28, h * 0.70, w * 0.20, h * 0.44);
      c.drawPath(bowl, fill);

      fill.color = const Color(0xFFF472B6);
      c.drawCircle(Offset(w * 0.37, h * 0.38), w * 0.15, fill);
      fill.color = const Color(0xFFFEF9C3);
      c.drawCircle(Offset(w * 0.63, h * 0.38), w * 0.15, fill);
      fill.color = Colors.white;
      c.drawCircle(Offset(w * 0.50, h * 0.28), w * 0.14, fill);
      fill.color = const Color(0xFFE11D48);
      c.drawCircle(Offset(w * 0.50, h * 0.17), w * 0.07, fill);
    }
  }

  void _paintSherbet(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()..style = PaintingStyle.stroke;

    if (stg == 1) {
      fill.color = const Color(0xFFE7D3B0);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.54),
          width: w * 0.54,
          height: h * 0.64,
        ),
        fill,
      );
      fill.color = const Color(0xFF16A34A);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.50),
          width: w * 0.30,
          height: h * 0.44,
        ),
        fill,
      );
      stroke
        ..color = const Color(0xFFA16207)
        ..strokeWidth = w * 0.04;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.54),
          width: w * 0.54,
          height: h * 0.64,
        ),
        stroke,
      );
    } else if (stg == 2) {
      final Path side = Path()
        ..moveTo(w * 0.16, h * 0.52)
        ..lineTo(w * 0.50, h * 0.74)
        ..lineTo(w * 0.84, h * 0.52)
        ..lineTo(w * 0.84, h * 0.66)
        ..lineTo(w * 0.50, h * 0.86)
        ..lineTo(w * 0.16, h * 0.66)
        ..close();
      fill.color = const Color(0xFFB45309);
      c.drawPath(side, fill);

      final Path top = Path()
        ..moveTo(w * 0.50, h * 0.24)
        ..lineTo(w * 0.84, h * 0.52)
        ..lineTo(w * 0.50, h * 0.74)
        ..lineTo(w * 0.16, h * 0.52)
        ..close();
      fill.color = const Color(0xFFF59E0B);
      c.drawPath(top, fill);

      fill.color = const Color(0xFF15803D);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.49),
          width: w * 0.26,
          height: h * 0.16,
        ),
        fill,
      );
    } else {
      fill.color = const Color(0xFF94A3B8);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.56),
          width: w * 0.82,
          height: h * 0.58,
        ),
        fill,
      );
      fill.color = const Color(0xFFD97706);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.54),
          width: w * 0.70,
          height: h * 0.46,
        ),
        fill,
      );
      fill.color = const Color(0xFF16A34A);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.53),
          width: w * 0.36,
          height: h * 0.24,
        ),
        fill,
      );
      fill.color = Colors.white;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.42),
          width: w * 0.18,
          height: h * 0.10,
        ),
        fill,
      );
    }
  }

  void _paintWaffle(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()..style = PaintingStyle.stroke;

    if (stg == 1) {
      fill.color = const Color(0xFFF59E0B);
      final Path drop = Path()
        ..moveTo(w * 0.50, h * 0.18)
        ..quadraticBezierTo(w * 0.80, h * 0.52, w * 0.72, h * 0.70)
        ..quadraticBezierTo(w * 0.50, h * 0.90, w * 0.28, h * 0.70)
        ..quadraticBezierTo(w * 0.20, h * 0.52, w * 0.50, h * 0.18);
      c.drawPath(drop, fill);
      fill.color = const Color(0xFFFEF08A);
      c.drawCircle(Offset(w * 0.41, h * 0.58), w * 0.06, fill);
    } else if (stg == 2) {
      for (int i = 0; i < 3; i++) {
        final double y = h * (0.68 - i * 0.13);
        fill.color = const Color(0xFFB45309);
        c.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.50, y + h * 0.05),
            width: w * 0.68,
            height: h * 0.22,
          ),
          fill,
        );
        fill.color = const Color(0xFFF59E0B);
        c.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.50, y),
            width: w * 0.66,
            height: h * 0.20,
          ),
          fill,
        );
      }
      fill.color = const Color(0xFFFEF08A);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.37),
            width: w * 0.20,
            height: h * 0.12,
          ),
          Radius.circular(w * 0.03),
        ),
        fill,
      );
    } else {
      fill.color = const Color(0xFFD97706);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.20, w * 0.68, h * 0.64),
          Radius.circular(w * 0.14),
        ),
        fill,
      );
      stroke
        ..color = const Color(0xFF92400E)
        ..strokeWidth = w * 0.045;
      for (final double f in [0.36, 0.50, 0.64]) {
        c.drawLine(Offset(w * f, h * 0.24), Offset(w * f, h * 0.80), stroke);
        c.drawLine(Offset(w * 0.20, h * f), Offset(w * 0.80, h * f), stroke);
      }
      fill.color = Colors.white;
      c.drawCircle(Offset(w * 0.50, h * 0.48), w * 0.14, fill);
      fill.color = const Color(0xFFE11D48);
      c.drawCircle(Offset(w * 0.50, h * 0.46), w * 0.08, fill);
    }
  }

  void _paintJuiceBar(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()..style = PaintingStyle.stroke;

    if (stg == 1) {
      fill.color = const Color(0xFFEA580C);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.34, fill);
      fill.color = const Color(0xFFFFEDD5);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.28, fill);
      fill.color = const Color(0xFFF97316);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.24, fill);
      stroke
        ..color = const Color(0xFFFFEDD5)
        ..strokeWidth = w * 0.03;
      for (int i = 0; i < 4; i++) {
        final double a = i * pi / 4;
        c.drawLine(
          Offset(w * 0.50 - cos(a) * w * 0.24, h * 0.52 - sin(a) * w * 0.24),
          Offset(w * 0.50 + cos(a) * w * 0.24, h * 0.52 + sin(a) * w * 0.24),
          stroke,
        );
      }
    } else if (stg == 2) {
      fill.color = const Color(0xFFF97316);
      c.drawCircle(Offset(w * 0.70, h * 0.28), w * 0.13, fill);
      fill.color = const Color(0xFFE0F2FE);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.28, h * 0.26, w * 0.42, h * 0.58),
          Radius.circular(w * 0.07),
        ),
        fill,
      );
      fill.color = const Color(0xFFFB923C);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.31, h * 0.36, w * 0.36, h * 0.45),
          Radius.circular(w * 0.05),
        ),
        fill,
      );
    } else {
      stroke
        ..color = const Color(0xFFEA580C)
        ..strokeWidth = w * 0.07;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.76, h * 0.52),
          width: w * 0.20,
          height: h * 0.32,
        ),
        stroke,
      );
      fill.color = const Color(0xFFF97316);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.22, h * 0.24, w * 0.50, h * 0.60),
          Radius.circular(w * 0.14),
        ),
        fill,
      );
      fill.color = const Color(0xFFFDE047);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.47, h * 0.42),
          width: w * 0.36,
          height: h * 0.18,
        ),
        fill,
      );
      fill.color = const Color(0xFF16A34A);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.47, h * 0.22),
          width: w * 0.22,
          height: h * 0.10,
        ),
        fill,
      );
    }
  }

  void _paintBistro(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (stg == 1) {
      final Path wedge = Path()
        ..moveTo(w * 0.18, h * 0.72)
        ..lineTo(w * 0.82, h * 0.72)
        ..lineTo(w * 0.74, h * 0.30)
        ..close();
      fill.color = const Color(0xFFFACC15);
      c.drawPath(wedge, fill);
      fill.color = const Color(0xFFCA8A04);
      c.drawCircle(Offset(w * 0.56, h * 0.58), w * 0.06, fill);
      c.drawCircle(Offset(w * 0.68, h * 0.48), w * 0.045, fill);
      c.drawCircle(Offset(w * 0.42, h * 0.64), w * 0.04, fill);
    } else if (stg == 2) {
      fill.color = const Color(0xFFD97706);
      final Path tri = Path()
        ..moveTo(w * 0.18, h * 0.76)
        ..lineTo(w * 0.82, h * 0.76)
        ..lineTo(w * 0.50, h * 0.24)
        ..close();
      c.drawPath(tri, fill);
      fill.color = const Color(0xFFFDE68A);
      final Path inner = Path()
        ..moveTo(w * 0.25, h * 0.71)
        ..lineTo(w * 0.75, h * 0.71)
        ..lineTo(w * 0.50, h * 0.31)
        ..close();
      c.drawPath(inner, fill);
      stroke
        ..color = const Color(0xFF92400E)
        ..strokeWidth = w * 0.04;
      c.drawLine(Offset(w * 0.38, h * 0.54), Offset(w * 0.62, h * 0.54), stroke);
      c.drawLine(Offset(w * 0.34, h * 0.64), Offset(w * 0.66, h * 0.64), stroke);
    } else {
      fill.color = const Color(0xFFD97706);
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.64, h * 0.26),
          topLeft: Radius.circular(w * 0.28),
          topRight: Radius.circular(w * 0.28),
          bottomLeft: Radius.circular(w * 0.06),
          bottomRight: Radius.circular(w * 0.06),
        ),
        fill,
      );
      fill.color = const Color(0xFF16A34A);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.15, h * 0.47, w * 0.70, h * 0.08),
          Radius.circular(w * 0.04),
        ),
        fill,
      );
      fill.color = const Color(0xFFFACC15);
      c.drawRect(Rect.fromLTWH(w * 0.18, h * 0.54, w * 0.64, h * 0.06), fill);
      fill.color = const Color(0xFF57220B);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.17, h * 0.59, w * 0.66, h * 0.12),
          Radius.circular(w * 0.06),
        ),
        fill,
      );
      fill.color = const Color(0xFFD97706);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.20, h * 0.71, w * 0.60, h * 0.12),
          Radius.circular(w * 0.06),
        ),
        fill,
      );
    }
  }

  void _paintSushi(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;

    if (stg == 1) {
      fill.color = const Color(0xFF15803D);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.54),
          width: w * 0.56,
          height: h * 0.70,
        ),
        fill,
      );
      fill.color = const Color(0xFFBEF264);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.54),
          width: w * 0.44,
          height: h * 0.58,
        ),
        fill,
      );
      fill.color = const Color(0xFF78350F);
      c.drawCircle(Offset(w * 0.50, h * 0.60), w * 0.13, fill);
    } else if (stg == 2) {
      fill.color = const Color(0xFF1E293B);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.34, fill);
      fill.color = Colors.white;
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.25, fill);
      fill.color = const Color(0xFFF97316);
      c.drawCircle(Offset(w * 0.46, h * 0.52), w * 0.11, fill);
      fill.color = const Color(0xFF16A34A);
      c.drawCircle(Offset(w * 0.58, h * 0.52), w * 0.06, fill);
    } else {
      fill.color = const Color(0xFF1E293B);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.12, h * 0.54, w * 0.76, h * 0.28),
          Radius.circular(w * 0.07),
        ),
        fill,
      );
      for (final double cx in [w * 0.34, w * 0.66]) {
        fill.color = Colors.white;
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.49),
              width: w * 0.26,
              height: h * 0.18,
            ),
            Radius.circular(w * 0.06),
          ),
          fill,
        );
        fill.color = const Color(0xFFF97316);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.40),
              width: w * 0.28,
              height: h * 0.12,
            ),
            Radius.circular(w * 0.05),
          ),
          fill,
        );
        fill.color = const Color(0xFF0F172A);
        c.drawRect(
          Rect.fromCenter(
            center: Offset(cx, h * 0.45),
            width: w * 0.07,
            height: h * 0.24,
          ),
          fill,
        );
      }
    }
  }

  void _paintPizza(Canvas c, double w, double h, int stg) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint stroke = Paint()..style = PaintingStyle.stroke;

    if (stg == 1) {
      fill.color = const Color(0xFFDC2626);
      c.drawCircle(Offset(w * 0.50, h * 0.56), w * 0.32, fill);
      fill.color = const Color(0xFF16A34A);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.27),
          width: w * 0.32,
          height: h * 0.12,
        ),
        fill,
      );
      fill.color = Colors.white.withAlpha(170);
      c.drawCircle(Offset(w * 0.39, h * 0.46), w * 0.05, fill);
    } else if (stg == 2) {
      final Path crust = Path()
        ..moveTo(w * 0.20, h * 0.26)
        ..quadraticBezierTo(w * 0.50, h * 0.16, w * 0.80, h * 0.26)
        ..lineTo(w * 0.50, h * 0.84)
        ..close();
      fill.color = const Color(0xFFD97706);
      c.drawPath(crust, fill);

      final Path cheese = Path()
        ..moveTo(w * 0.26, h * 0.33)
        ..lineTo(w * 0.74, h * 0.33)
        ..lineTo(w * 0.50, h * 0.80)
        ..close();
      fill.color = const Color(0xFFFACC15);
      c.drawPath(cheese, fill);

      fill.color = const Color(0xFFDC2626);
      c.drawCircle(Offset(w * 0.44, h * 0.44), w * 0.065, fill);
      c.drawCircle(Offset(w * 0.58, h * 0.46), w * 0.06, fill);
      c.drawCircle(Offset(w * 0.50, h * 0.60), w * 0.06, fill);
    } else {
      fill.color = const Color(0xFFD97706);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.36, fill);
      fill.color = const Color(0xFFFACC15);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.29, fill);

      stroke
        ..color = const Color(0xFFB45309).withAlpha(130)
        ..strokeWidth = w * 0.025;
      c.drawLine(Offset(w * 0.21, h * 0.52), Offset(w * 0.79, h * 0.52), stroke);
      c.drawLine(Offset(w * 0.50, h * 0.23), Offset(w * 0.50, h * 0.81), stroke);

      fill.color = const Color(0xFFDC2626);
      for (final Offset p in [
        Offset(w * 0.38, h * 0.40),
        Offset(w * 0.62, h * 0.40),
        Offset(w * 0.38, h * 0.64),
        Offset(w * 0.62, h * 0.64),
      ]) {
        c.drawCircle(p, w * 0.055, fill);
      }
      fill.color = const Color(0xFF16A34A);
      c.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.045, fill);
    }
  }

  @override
  bool shouldRepaint(covariant CafeIconPainter oldDelegate) {
    return oldDelegate.familyId != familyId || oldDelegate.stage != stage;
  }
}