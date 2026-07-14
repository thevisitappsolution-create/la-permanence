import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../theme.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';

/// Phase 2 — Interrogatoire : 3 points d'action parmi 5-6 questions ;
/// certaines révèlent des faits clés, d'autres sont des fausses pistes (PRD §4).
class PhaseInterrogatoire extends StatelessWidget {
  const PhaseInterrogatoire({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);
    final caseFile = session.caseFile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text: session.paLeft > 0
              ? 'Tu as ${session.paLeft} point${session.paLeft > 1 ? 's' : ''} d\'action. Choisis bien : certaines questions révèlent des faits clés, d\'autres sont des fausses pistes.'
              : 'Plus de points d\'action. Passe à l\'analyse avec ce que tu as appris.',
          expression: session.paLeft > 0 ? TamponExpression.reflexion : TamponExpression.neutre,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text('POINTS D\'ACTION', style: AppText.label(context)),
            const SizedBox(width: 10),
            for (var i = 0; i < caseFile.actionPoints; i++)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.circle,
                  size: 12,
                  color: i < session.paLeft ? colors.stampRed : colors.kraftDeep,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ...caseFile.questions.map((q) {
          final asked = session.askedQuestionIds.contains(q.id);
          final fact = asked ? caseFile.factById(q.revealsFactId) : null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              onTap: asked || !session.canAsk ? null : () => session.ask(q),
              borderColor: asked ? colors.kraftDeep : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        asked ? Icons.check_circle_outline : Icons.help_outline,
                        size: 18,
                        color: asked
                            ? colors.verdictGreen
                            : (session.canAsk ? colors.stampRed : colors.inkSoft),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(q.text, style: AppText.bodyStrong(context)),
                      ),
                    ],
                  ),
                  if (asked) ...[
                    const SizedBox(height: 10),
                    Text(q.answer, style: AppText.voice(context, size: 15)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.kraft.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            q.isKey ? Icons.key : Icons.notes,
                            size: 16,
                            color: q.isKey ? colors.gold : colors.inkSoft,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Fait consigné : ${fact!.text}',
                              style: AppText.small(context).copyWith(color: colors.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Passer à l\'analyse',
          icon: Icons.rule,
          onPressed: session.askedQuestionIds.isEmpty
              ? null
              : () async {
                  if (session.paLeft > 0) {
                    final go = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.of(ctx).card,
                        title: Text('Il te reste des points d\'action', style: AppText.title(ctx)),
                        content: Text(
                          'Tu peux encore poser ${session.paLeft} question${session.paLeft > 1 ? 's' : ''}. Passer à l\'analyse quand même ?',
                          style: AppText.body(ctx),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Continuer d\'interroger')),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Passer à l\'analyse')),
                        ],
                      ),
                    );
                    if (go != true) return;
                  }
                  session.goTo(session.nextPhase);
                },
        ),
      ],
    );
  }
}
