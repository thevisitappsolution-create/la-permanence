import 'package:flutter/material.dart';

import '../theme.dart';

/// Petits composants partagés du thème « dossier judiciaire moderne ».

class PaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? colors.kraftDeep.withValues(alpha: 0.45)),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: card,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text.toUpperCase(), style: AppText.label(context)),
    );
  }
}

class DifficultyChip extends StatelessWidget {
  final String difficulty;

  const DifficultyChip(this.difficulty, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = switch (difficulty.toLowerCase()) {
      'facile' => colors.verdictGreen,
      'moyen' => colors.gold,
      'difficile' => colors.stampRed,
      _ => colors.ink,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        difficulty,
        style: AppText.small(context).copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class StarsRow extends StatelessWidget {
  final int earned;
  final double size;

  const StarsRow({super.key, required this.earned, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Icon(
          i < earned ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: i < earned ? colors.gold : colors.inkSoft.withValues(alpha: 0.5),
        );
      }),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const PrimaryButton({super.key, required this.label, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: colors.ink,
        foregroundColor: colors.paper,
        disabledBackgroundColor: colors.inkSoft.withValues(alpha: 0.25),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class ArticlePill extends StatelessWidget {
  final String article;

  const ArticlePill(this.article, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.kraft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        article,
        style: AppText.small(context).copyWith(
          color: colors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Jauge de maîtrise (Mémo et fiches, PRD §5.2).
class MasteryGauge extends StatelessWidget {
  final double value;
  final String? label;

  const MasteryGauge({super.key, required this.value, this.label});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(label!, style: AppText.small(context)),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 7,
            backgroundColor: colors.kraft,
            valueColor: AlwaysStoppedAnimation(
              value >= 0.7 ? colors.verdictGreen : (value >= 0.4 ? colors.gold : colors.stampRed),
            ),
          ),
        ),
      ],
    );
  }
}
