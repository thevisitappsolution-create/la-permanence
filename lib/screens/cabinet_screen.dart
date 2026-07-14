import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/content_service.dart';
import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/client_avatar.dart';
import '../widgets/tampon.dart';
import '../widgets/ui.dart';
import 'case_flow/case_flow_screen.dart';

/// Écran d'accueil : le cabinet, avec Tampon et les clients en attente
/// devant la porte (PRD §6.3).
class CabinetScreen extends StatelessWidget {
  const CabinetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = context.read<ContentService>();
    final progress = context.watch<ProgressService>();
    final colors = AppColors.of(context);

    final dueCount = progress.dueFiches(content).length;
    final String welcome;
    final TamponExpression expression;
    if (progress.casesSolved == 0) {
      welcome =
          'Bienvenue à la permanence ! Ici, les gens du quartier viennent raconter leurs galères de travail. À toi de trier les faits, de distinguer l\'injuste de l\'illégal, et de rendre ton verdict. Ton premier client t\'attend.';
      expression = TamponExpression.accueil;
    } else if (dueCount > 0 && progress.reviewsDoneToday < ProgressService.dailyReviewGoal) {
      welcome =
          'Avant les clients, ta mémoire : $dueCount fiche${dueCount > 1 ? 's' : ''} à réviser aujourd\'hui. Trois questions et c\'est plié — onglet Révision.';
      expression = TamponExpression.lecture;
    } else {
      welcome = 'Un nouveau client t\'attend… La salle ne désemplit pas — c\'est bon signe pour toi, moins pour le droit du travail.';
      expression = TamponExpression.neutre;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('La Permanence'),
        actions: [
          if (progress.streak > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.gold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_fire_department, size: 16, color: colors.gold),
                      const SizedBox(width: 4),
                      Text('${progress.streak} j', style: AppText.bodyStrong(context, size: 13)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TamponBubble(text: welcome, expression: expression),
          for (final chapter in [1, 2, 3]) ...[
            SectionTitle('Chapitre $chapter — ${ContentService.chapterNames[chapter]}'),
            ...content.casesOfChapter(chapter).map((c) {
              final character = content.characterOf(c);
              final result = progress.resultOf(c.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PaperCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CaseFlowScreen(caseFile: c)),
                  ),
                  child: Row(
                    children: [
                      ClientAvatar(
                        character: character,
                        expression: result == null ? ClientExpression.inquiet : ClientExpression.soulage,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title, style: AppText.title(context, size: 17)),
                            const SizedBox(height: 2),
                            Text(
                              '${character.name}, ${character.age} ans · ${character.job}',
                              style: AppText.small(context),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                DifficultyChip(c.difficulty),
                                const SizedBox(width: 8),
                                if (result != null) StarsRow(earned: result.stars, size: 15),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Icon(
                            result == null ? Icons.folder_open : Icons.replay,
                            color: colors.stampRed,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            result == null ? 'Ouvrir' : 'Rejouer',
                            style: AppText.small(context, size: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.kraft.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Prototype : 5 cas pilotes jouables (annexe A du PRD). Le MVP visera 30 cas '
              '— chaque cas est vérifié sur Légifrance puis relu par un juriste partenaire avant publication.',
              style: AppText.small(context),
            ),
          ),
        ],
      ),
    );
  }
}
