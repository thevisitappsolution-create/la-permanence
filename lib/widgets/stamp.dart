import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Le coup de tampon incliné LÉGAL / ILLÉGAL — l'élément signature du jeu
/// (PRD §3 et §7) : moment de feedback central, sonore et haptique.
class VerdictStamp extends StatefulWidget {
  final String text;
  final bool legal;
  final bool animate;
  final double fontSize;

  const VerdictStamp({
    super.key,
    required this.text,
    required this.legal,
    this.animate = true,
    this.fontSize = 40,
  });

  @override
  State<VerdictStamp> createState() => _VerdictStampState();
}

class _VerdictStampState extends State<VerdictStamp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  bool _impactDone = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _scale = Tween(begin: 2.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInExpo),
    );
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.35)),
    );
    _controller.addListener(_onTick);
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  void _onTick() {
    // Le « choc » : haptique + son au moment où le tampon touche le papier.
    if (!_impactDone && _controller.value > 0.95) {
      _impactDone = true;
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.click);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = widget.legal ? colors.verdictGreen : colors.stampRed;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.scale(scale: _scale.value, child: child),
      ),
      child: Transform.rotate(
        angle: -pi / 18,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: widget.fontSize * 0.5,
            vertical: widget.fontSize * 0.18,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: widget.fontSize * 0.09),
            borderRadius: BorderRadius.circular(widget.fontSize * 0.22),
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: widget.fontSize,
              letterSpacing: widget.fontSize * 0.08,
              color: color,
              fontWeight: FontWeight.w800,
              fontVariations: const [FontVariation('wght', 800)],
            ),
          ),
        ),
      ),
    );
  }
}
