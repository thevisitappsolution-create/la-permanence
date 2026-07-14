import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Expressions de la mascotte « Tampon », le tampon encreur vivant (PRD §6.1).
enum TamponExpression { neutre, accueil, reflexion, victoire, grimace, alerte, sommeil, lecture }

/// Mascotte dessinée en vectoriel flat : poignée en bois, corps d'encre,
/// deux yeux ronds. Remplacée à terme par les assets illustrés (annexe B).
class Tampon extends StatelessWidget {
  final TamponExpression expression;
  final double size;

  const Tampon({super.key, this.expression = TamponExpression.neutre, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.15),
      painter: _TamponPainter(expression, AppColors.of(context)),
    );
  }
}

class _TamponPainter extends CustomPainter {
  final TamponExpression expression;
  final AppColors colors;

  _TamponPainter(this.expression, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    const wood = Color(0xFFB68A5C);
    _paintBody(canvas, size.width, size.height, wood);
  }

  void _paintBody(Canvas canvas, double w, double h, Color wood) {
    const ink = Color(0xFF1E2B45);
    final paint = Paint()..style = PaintingStyle.fill;

    // Bouton de la poignée.
    paint.color = wood;
    canvas.drawCircle(Offset(w * 0.5, h * 0.13), w * 0.13, paint);
    // Tige.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.3), width: w * 0.14, height: h * 0.26),
        Radius.circular(w * 0.06),
      ),
      paint,
    );
    // Base bois évasée.
    final basePath = Path()
      ..moveTo(w * 0.3, h * 0.36)
      ..lineTo(w * 0.7, h * 0.36)
      ..quadraticBezierTo(w * 0.82, h * 0.44, w * 0.82, h * 0.5)
      ..lineTo(w * 0.18, h * 0.5)
      ..quadraticBezierTo(w * 0.18, h * 0.44, w * 0.3, h * 0.36)
      ..close();
    canvas.drawPath(basePath, paint);

    // Corps d'encre.
    paint.color = ink;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.14, h * 0.5, w * 0.72, h * 0.42),
        bottomLeft: Radius.circular(w * 0.1),
        bottomRight: Radius.circular(w * 0.1),
        topLeft: Radius.circular(w * 0.04),
        topRight: Radius.circular(w * 0.04),
      ),
      paint,
    );

    _paintFace(canvas, w, h, ink);
  }

  void _paintFace(Canvas canvas, double w, double h, Color ink) {
    final white = Paint()..color = const Color(0xFFF6F1E7);
    final pupil = Paint()..color = ink;
    final faceY = h * 0.66;
    final eyeR = w * 0.085;
    final leftEye = Offset(w * 0.36, faceY);
    final rightEye = Offset(w * 0.64, faceY);

    final sleeping = expression == TamponExpression.sommeil;
    final happy = expression == TamponExpression.victoire;

    if (sleeping || happy) {
      // Yeux fermés : arcs « n » pour la victoire, traits pour le sommeil.
      final stroke = Paint()
        ..color = const Color(0xFFF6F1E7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round;
      for (final c in [leftEye, rightEye]) {
        if (happy) {
          canvas.drawArc(Rect.fromCircle(center: c, radius: eyeR * 0.9), pi, pi, false, stroke);
        } else {
          canvas.drawLine(c.translate(-eyeR * 0.8, 0), c.translate(eyeR * 0.8, 0), stroke);
        }
      }
    } else {
      canvas.drawCircle(leftEye, eyeR, white);
      canvas.drawCircle(rightEye, eyeR, white);
      // Pupilles : levées en réflexion, sinon centrées.
      final dy = expression == TamponExpression.reflexion ? -eyeR * 0.4 : 0.0;
      final dx = expression == TamponExpression.lecture ? eyeR * 0.35 : 0.0;
      canvas.drawCircle(leftEye.translate(dx, dy), eyeR * 0.45, pupil);
      canvas.drawCircle(rightEye.translate(dx, dy), eyeR * 0.45, pupil);
    }

    // Sourcils en alerte / grimace.
    if (expression == TamponExpression.alerte || expression == TamponExpression.grimace) {
      final brow = Paint()
        ..color = const Color(0xFFF6F1E7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(leftEye.translate(-eyeR * 0.8, -eyeR * 1.6),
          leftEye.translate(eyeR * 0.6, -eyeR * 1.2), brow);
      canvas.drawLine(rightEye.translate(eyeR * 0.8, -eyeR * 1.6),
          rightEye.translate(-eyeR * 0.6, -eyeR * 1.2), brow);
    }

    // Bouche.
    final mouth = Paint()
      ..color = const Color(0xFFF6F1E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    final mouthCenter = Offset(w * 0.5, h * 0.8);
    switch (expression) {
      case TamponExpression.accueil:
      case TamponExpression.victoire:
        canvas.drawArc(
            Rect.fromCenter(center: mouthCenter, width: w * 0.24, height: w * 0.16),
            0.2, pi - 0.4, false, mouth);
      case TamponExpression.grimace:
        final p = Path()..moveTo(w * 0.38, h * 0.81);
        p.lineTo(w * 0.44, h * 0.79);
        p.lineTo(w * 0.5, h * 0.81);
        p.lineTo(w * 0.56, h * 0.79);
        p.lineTo(w * 0.62, h * 0.81);
        canvas.drawPath(p, mouth);
      case TamponExpression.alerte:
        canvas.drawOval(
            Rect.fromCenter(center: mouthCenter, width: w * 0.1, height: w * 0.12),
            Paint()..color = const Color(0xFFF6F1E7));
      case TamponExpression.reflexion:
        canvas.drawLine(Offset(w * 0.44, h * 0.8), Offset(w * 0.58, h * 0.79), mouth);
      default:
        canvas.drawLine(Offset(w * 0.42, h * 0.8), Offset(w * 0.58, h * 0.8), mouth);
    }
  }

  @override
  bool shouldRepaint(_TamponPainter old) =>
      old.expression != expression || old.colors != colors;
}

/// Tampon qui parle : mascotte + bulle. Porte l'onboarding, les rappels de
/// règles et les mises en garde (PRD §6.1).
class TamponBubble extends StatelessWidget {
  final String text;
  final TamponExpression expression;

  const TamponBubble({super.key, required this.text, this.expression = TamponExpression.neutre});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tampon(expression: expression, size: 56),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colors.kraft,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Text(text, style: AppText.body(context)),
          ),
        ),
      ],
    );
  }
}
