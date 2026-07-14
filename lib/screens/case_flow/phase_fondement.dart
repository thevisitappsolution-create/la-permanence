import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';

/// Phase 4 — Fondement : associer chaque irrégularité au bon article parmi
/// 3 propositions aux distracteurs plausibles (PRD §4).
class PhaseFondement extends StatefulWidget {
  const PhaseFondement({super.key});

  @override
  State<PhaseFondement> createState() => _PhaseFondementState();
}

class _PhaseFondementState extends State<PhaseFondement> {
  final Map<String, List<int>> _shuffledOrders = {};

  List<int> _orderFor(Irregularity irr) => _shuffledOrders.putIfAbsent(
        irr.id,
        () => List.generate(irr.foundations.length, (i) => i)..shuffle(Random()),
      );

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);
    final irr = session.currentIrregularity;

    if (irr == null) {
      // Toutes les irrégularités repérées sont fondées.
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Tampon(expression: TamponExpression.victoire, size: 80),
              const SizedBox(height: 16),
              Text('Dossier fondé.', style: AppText.title(context)),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Estimer les sanctions',
                icon: Icons.balance,
                onPressed: () => session.goTo(session.nextPhase),
              ),
            ],
          ),
        ),
      );
    }

    final chosenIndex = session.foundationChoices[irr.id];
    final answered = chosenIndex != null;
    final order = _orderFor(irr);
    final total = session.spottedIrregularities.length;
    final position = session.currentIrregularityIndex + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text: answered
              ? (irr.foundations[chosenIndex].correct
                  ? 'Exact ! C\'est le bon fondement. Retiens l\'article : tu le retrouveras dans ton Mémo.'
                  : 'Raté. Regarde pourquoi — les distracteurs sont plausibles, c\'est fait exprès.')
              : 'Irrégularité $position sur $total. Sur quel fondement appuies-tu ce grief ? Un seul est correct.',
          expression: answered
              ? (irr.foundations[chosenIndex].correct ? TamponExpression.victoire : TamponExpression.grimace)
              : TamponExpression.reflexion,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.stampRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.stampRed.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Icons.priority_high, color: colors.stampRed, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(irr.label, style: AppText.bodyStrong(context))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...order.map((i) {
          final f = irr.foundations[i];
          final isChosen = chosenIndex == i;
          Color? border;
          if (answered && f.correct) border = colors.verdictGreen;
          if (answered && isChosen && !f.correct) border = colors.stampRed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              onTap: answered ? null : () => session.chooseFoundation(irr, i),
              borderColor: border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.text, style: AppText.body(context)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ArticlePill(f.article),
                      const Spacer(),
                      if (answered && f.correct)
                        Icon(Icons.check_circle, color: colors.verdictGreen, size: 20),
                      if (answered && isChosen && !f.correct)
                        Icon(Icons.cancel, color: colors.stampRed, size: 20),
                    ],
                  ),
                  if (answered && !f.correct && (isChosen || f.whyWrong != null) && f.whyWrong != null) ...[
                    const SizedBox(height: 8),
                    Text(f.whyWrong!, style: AppText.small(context, size: 13)),
                  ],
                ],
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 8),
          PrimaryButton(
            label: position < total ? 'Irrégularité suivante' : 'Continuer',
            icon: Icons.arrow_forward,
            onPressed: () {
              if (position < total) {
                session.nextIrregularity();
              } else {
                session.goTo(session.nextPhase);
              }
            },
          ),
        ],
      ],
    );
  }
}

/// Phase Conseil (cas expert sans irrégularité, PRD §4) : que dire au client,
/// avec des options volontairement frauduleuses à refuser — dimension éthique.
class PhaseConseil extends StatefulWidget {
  const PhaseConseil({super.key});

  @override
  State<PhaseConseil> createState() => _PhaseConseilState();
}

class _PhaseConseilState extends State<PhaseConseil> {
  List<int>? _order;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);
    final conseil = session.caseFile.conseil!;
    _order ??= List.generate(conseil.options.length, (i) => i)..shuffle(Random());

    final chosenId = session.conseilChoiceId;
    final chosen = chosenId == null
        ? null
        : conseil.options.firstWhere((o) => o.id == chosenId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text: chosen == null
              ? conseil.intro
              : (chosen.fraudulent
                  ? 'STOP. Ce que tu viens de proposer est une infraction pénale. Un défenseur ne fraude jamais — relis le retour ci-dessous.'
                  : (chosen.correct
                      ? 'C\'est le bon conseil. Dire la vérité à un client qui a tort, c\'est aussi ça, défendre.'
                      : 'Ce n\'est pas le bon conseil. Regarde pourquoi.')),
          expression: chosen == null
              ? TamponExpression.reflexion
              : (chosen.fraudulent
                  ? TamponExpression.alerte
                  : (chosen.correct ? TamponExpression.victoire : TamponExpression.grimace)),
        ),
        const SizedBox(height: 14),
        PaperCard(
          child: Text(conseil.question, style: AppText.title(context, size: 18)),
        ),
        const SizedBox(height: 12),
        ..._order!.map((i) {
          final option = conseil.options[i];
          final isChosen = chosenId == option.id;
          Color? border;
          if (chosen != null && option.correct) border = colors.verdictGreen;
          if (chosen != null && isChosen && !option.correct) border = colors.stampRed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              onTap: chosen != null ? null : () => session.chooseConseil(option.id),
              borderColor: border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.text, style: AppText.body(context)),
                  if (chosen != null && (isChosen || option.correct)) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (option.fraudulent
                                ? colors.stampRed
                                : option.correct
                                    ? colors.verdictGreen
                                    : colors.gold)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(option.feedback, style: AppText.body(context, size: 13.5)),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        if (chosen != null) ...[
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Voir le verdict',
            icon: Icons.approval,
            onPressed: () => session.goTo(session.nextPhase),
          ),
        ],
      ],
    );
  }
}
