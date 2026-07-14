import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../theme.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';

/// Phase 3 — Analyse : sélectionner les faits illégaux parmi les faits
/// collectés ; il peut n'y en avoir aucun (PRD §4). Après validation, débrief
/// fait par fait — c'est là que s'apprend la différence injuste/illégal.
class PhaseAnalyse extends StatelessWidget {
  const PhaseAnalyse({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);
    final facts = session.revealedFacts;
    final validated = session.analysisValidated;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text: validated
              ? 'Voici le débrief, fait par fait. Retiens bien les pièges : le choquant n\'est pas toujours illégal, et inversement.'
              : (session.caseFile.analysisHint ??
                  'Parmi les faits consignés, retiens uniquement ceux qui sont illégaux. Attention : ton client mélange peut-être injuste et illégal… il peut n\'y avoir aucune irrégularité.'),
          expression: validated ? TamponExpression.lecture : TamponExpression.alerte,
        ),
        const SizedBox(height: 14),
        ...facts.map((fact) {
          final selected = session.selectedFactIds.contains(fact.id);
          if (!validated) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaperCard(
                onTap: () => session.toggleFact(fact.id),
                borderColor: selected ? colors.stampRed : null,
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.check_box : Icons.check_box_outline_blank,
                      color: selected ? colors.stampRed : colors.inkSoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(fact.text, style: AppText.body(context))),
                  ],
                ),
              ),
            );
          }
          // Débrief après validation.
          final correct = fact.illegal == selected;
          final statusColor = fact.illegal ? colors.stampRed : colors.verdictGreen;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              borderColor: statusColor.withValues(alpha: 0.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          fact.illegal ? 'ILLÉGAL' : 'LÉGAL',
                          style: AppText.small(context, size: 11)
                              .copyWith(color: statusColor, fontWeight: FontWeight.w700, letterSpacing: 1),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        correct ? Icons.check_circle : Icons.cancel,
                        size: 18,
                        color: correct ? colors.verdictGreen : colors.stampRed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        correct ? 'Bien vu' : 'Manqué',
                        style: AppText.small(context).copyWith(
                          color: correct ? colors.verdictGreen : colors.stampRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(fact.text, style: AppText.bodyStrong(context)),
                  if (fact.debrief.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(fact.debrief, style: AppText.body(context, size: 14).copyWith(color: colors.inkSoft)),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        if (!validated)
          PrimaryButton(
            label: session.selectedFactIds.isEmpty
                ? 'Valider : aucun fait illégal'
                : 'Valider ma sélection (${session.selectedFactIds.length})',
            icon: Icons.gavel,
            onPressed: () async {
              if (session.selectedFactIds.isEmpty) {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.of(ctx).card,
                    title: Text('Aucune irrégularité ?', style: AppText.title(ctx)),
                    content: Text(
                      'Tu affirmes que rien dans ce dossier n\'est illégal. Un bon défenseur sait le dire — mais en es-tu sûr ?',
                      style: AppText.body(ctx),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Revoir les faits')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('J\'assume')),
                    ],
                  ),
                );
                if (sure != true) return;
              }
              session.validateAnalysis();
            },
          )
        else
          PrimaryButton(
            label: 'Continuer',
            icon: Icons.arrow_forward,
            onPressed: () => session.goTo(session.nextPhase),
          ),
      ],
    );
  }
}
