import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../theme.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';

/// Phase 5 — Sanction : estimer ce que risque l'employeur sur les trois plans
/// (réparation / amende / pénal) en QCM d'ordres de grandeur (PRD §4).
/// C'est ici que s'apprennent les montants marquants et le rapport de force.
class PhaseSanction extends StatelessWidget {
  const PhaseSanction({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);
    final sanction = session.currentSanction;

    if (sanction == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Tampon(expression: TamponExpression.accueil, size: 80),
              const SizedBox(height: 16),
              Text('L\'addition est posée.', style: AppText.title(context)),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Rendre le verdict',
                icon: Icons.approval,
                onPressed: () => session.goTo(session.nextPhase),
              ),
            ],
          ),
        ),
      );
    }

    final chosen = session.sanctionChoices[sanction.id];
    final answered = chosen != null;
    final total = session.caseFile.sanctions.length;
    final position = session.currentSanctionIndex + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text: answered
              ? (chosen == sanction.correctIndex
                  ? 'Juste prix ! Ces ordres de grandeur, c\'est le rapport de force réel.'
                  : 'À côté. Retiens le vrai montant : c\'est lui qui pèse dans une négociation.')
              : 'Question $position sur $total. Que risque vraiment l\'employeur ? Estime l\'ordre de grandeur.',
          expression: answered
              ? (chosen == sanction.correctIndex ? TamponExpression.victoire : TamponExpression.grimace)
              : TamponExpression.reflexion,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.ink.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                sanction.plan.toUpperCase(),
                style: AppText.label(context).copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        PaperCard(
          child: Text(sanction.question, style: AppText.title(context, size: 18)),
        ),
        const SizedBox(height: 12),
        ...List.generate(sanction.options.length, (i) {
          final isChosen = chosen == i;
          Color? border;
          if (answered && i == sanction.correctIndex) border = colors.verdictGreen;
          if (answered && isChosen && i != sanction.correctIndex) border = colors.stampRed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              onTap: answered ? null : () => session.chooseSanction(sanction, i),
              borderColor: border,
              child: Row(
                children: [
                  Expanded(child: Text(sanction.options[i], style: AppText.bodyStrong(context))),
                  if (answered && i == sanction.correctIndex)
                    Icon(Icons.check_circle, color: colors.verdictGreen, size: 20),
                  if (answered && isChosen && i != sanction.correctIndex)
                    Icon(Icons.cancel, color: colors.stampRed, size: 20),
                ],
              ),
            ),
          );
        }),
        if (answered) ...[
          PaperCard(
            borderColor: colors.gold.withValues(alpha: 0.6),
            child: Text(sanction.explanation, style: AppText.body(context, size: 14)),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: position < total ? 'Question suivante' : 'Rendre le verdict',
            icon: position < total ? Icons.arrow_forward : Icons.approval,
            onPressed: () => position < total
                ? session.nextSanction()
                : session.goTo(session.nextPhase),
          ),
        ],
      ],
    );
  }
}
