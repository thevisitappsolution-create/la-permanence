import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme.dart';

/// Expressions des clients (PRD §6.2 : neutre, inquiet, en colère, soulagé).
enum ClientExpression { neutre, inquiet, colere, soulage }

/// Buste dans un cercle, style flat, palette du thème. Placeholder digne et
/// neutre en attendant les assets illustrés (charte §6.2, annexe B).
class ClientAvatar extends StatelessWidget {
  final Character character;
  final ClientExpression expression;
  final double size;

  const ClientAvatar({
    super.key,
    required this.character,
    this.expression = ClientExpression.neutre,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.kraft, shape: BoxShape.circle),
      child: CustomPaint(painter: _BustPainter(character.color, expression)),
    );
  }
}

class _BustPainter extends CustomPainter {
  final Color tint;
  final ClientExpression expression;

  _BustPainter(this.tint, this.expression);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, w, h)));

    final body = Paint()..color = tint;
    // Épaules.
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 1.05), width: w * 0.85, height: h * 0.75), body);
    // Tête.
    final headCenter = Offset(w * 0.5, h * 0.42);
    final headR = w * 0.24;
    canvas.drawCircle(headCenter, headR, body);

    // Visage minimal : deux yeux + bouche selon l'expression.
    final paper = Paint()..color = const Color(0xFFF6F1E7);
    final eyeR = headR * 0.14;
    final eyeY = headCenter.dy - headR * 0.08;
    canvas.drawCircle(Offset(headCenter.dx - headR * 0.38, eyeY), eyeR, paper);
    canvas.drawCircle(Offset(headCenter.dx + headR * 0.38, eyeY), eyeR, paper);

    final stroke = Paint()
      ..color = const Color(0xFFF6F1E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = headR * 0.11
      ..strokeCap = StrokeCap.round;
    final mouthY = headCenter.dy + headR * 0.42;
    switch (expression) {
      case ClientExpression.soulage:
        canvas.drawArc(
            Rect.fromCenter(center: Offset(headCenter.dx, mouthY - headR * 0.1), width: headR * 0.7, height: headR * 0.5),
            0.3, 2.5, false, stroke);
      case ClientExpression.inquiet:
        canvas.drawArc(
            Rect.fromCenter(center: Offset(headCenter.dx, mouthY + headR * 0.15), width: headR * 0.6, height: headR * 0.4),
            3.5, 2.4, false, stroke);
        // Sourcils inquiets.
        canvas.drawLine(Offset(headCenter.dx - headR * 0.5, eyeY - headR * 0.32),
            Offset(headCenter.dx - headR * 0.2, eyeY - headR * 0.42), stroke);
        canvas.drawLine(Offset(headCenter.dx + headR * 0.5, eyeY - headR * 0.32),
            Offset(headCenter.dx + headR * 0.2, eyeY - headR * 0.42), stroke);
      case ClientExpression.colere:
        canvas.drawLine(Offset(headCenter.dx - headR * 0.3, mouthY),
            Offset(headCenter.dx + headR * 0.3, mouthY), stroke);
        canvas.drawLine(Offset(headCenter.dx - headR * 0.55, eyeY - headR * 0.45),
            Offset(headCenter.dx - headR * 0.15, eyeY - headR * 0.25), stroke);
        canvas.drawLine(Offset(headCenter.dx + headR * 0.55, eyeY - headR * 0.45),
            Offset(headCenter.dx + headR * 0.15, eyeY - headR * 0.25), stroke);
      case ClientExpression.neutre:
        canvas.drawLine(Offset(headCenter.dx - headR * 0.25, mouthY),
            Offset(headCenter.dx + headR * 0.25, mouthY), stroke);
    }
  }

  @override
  bool shouldRepaint(_BustPainter old) =>
      old.tint != tint || old.expression != expression;
}
