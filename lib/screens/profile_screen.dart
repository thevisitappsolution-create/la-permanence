import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/tampon.dart';
import '../widgets/ui.dart';
import 'disclaimer.dart';

/// Profil : grade et XP (PRD §5.1), badges, série, et surtout le renvoi vers
/// les ressources réelles (PRD §10).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _resources = [
    ('Inspection du travail (DREETS)', 'https://dreets.gouv.fr'),
    ('Défenseur des droits', 'https://www.defenseurdesdroits.fr'),
    ('Points-justice — aide juridique gratuite', 'https://www.justice.fr'),
    ('Conseil de prud\'hommes', 'https://www.justice.fr/themes/prudhommes'),
    ('France Travail', 'https://www.francetravail.fr'),
    ('Légifrance — les textes officiels', 'https://www.legifrance.gouv.fr'),
  ];

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final colors = AppColors.of(context);
    final grade = progress.grade;
    final nextGrade = progress.nextGrade;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon parcours')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PaperCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Tampon(
                  expression: progress.casesSolved > 0
                      ? TamponExpression.victoire
                      : TamponExpression.accueil,
                  size: 64,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(grade.name, style: AppText.display(context, size: 24)),
                      const SizedBox(height: 4),
                      Text('${progress.xp} XP', style: AppText.small(context)),
                      if (nextGrade != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (progress.xp - grade.xpMin) /
                                (nextGrade.xpMin - grade.xpMin),
                            minHeight: 7,
                            backgroundColor: colors.kraft,
                            valueColor: AlwaysStoppedAnimation(colors.gold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Prochain grade : ${nextGrade.name} (${nextGrade.xpMin} XP)',
                          style: AppText.small(context, size: 11.5),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(context, Icons.folder_shared, '${progress.casesSolved}', 'cas résolus'),
              const SizedBox(width: 10),
              _statCard(context, Icons.star_rounded, '${progress.totalStars}', 'étoiles'),
              const SizedBox(width: 10),
              _statCard(context, Icons.local_fire_department, '${progress.streak}', 'jours de série'),
            ],
          ),
          const SectionTitle('Badges'),
          ...allBadges.map((badge) {
            final earned = progress.hasBadge(badge.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PaperCard(
                child: Row(
                  children: [
                    Icon(
                      earned ? Icons.military_tech : Icons.lock_outline,
                      color: earned ? colors.gold : colors.inkSoft,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            badge.name,
                            style: AppText.bodyStrong(context).copyWith(
                              color: earned ? colors.ink : colors.inkSoft,
                            ),
                          ),
                          Text(badge.description, style: AppText.small(context)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SectionTitle('Ressources réelles'),
          Text(
            'Face à une vraie situation, ce sont eux qu\'il faut contacter — pas une app.',
            style: AppText.small(context),
          ),
          const SizedBox(height: 8),
          ..._resources.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PaperCard(
                  onTap: () => launchUrl(Uri.parse(r.$2), mode: LaunchMode.externalApplication),
                  child: Row(
                    children: [
                      Icon(Icons.support_agent, size: 20, color: colors.verdictGreen),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r.$1, style: AppText.body(context, size: 14))),
                      Icon(Icons.open_in_new, size: 16, color: colors.inkSoft),
                    ],
                  ),
                ),
              )),
          const SectionTitle('À propos'),
          PaperCard(
            onTap: () => showDisclaimerDialog(context, dismissible: true),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 20, color: colors.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Relire l\'avertissement « information ≠ conseil »',
                      style: AppText.body(context, size: 14)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'La Permanence · prototype v0.1\n'
            'Vie privée : aucune donnée ne quitte cet appareil (pas de compte, pas de pub, pas de traceur). '
            'La synchronisation cloud optionnelle et conforme RGPD arrivera avec le MVP.',
            style: AppText.small(context, size: 11.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, IconData icon, String value, String label) {
    final colors = AppColors.of(context);
    return Expanded(
      child: PaperCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: colors.gold, size: 22),
            const SizedBox(height: 6),
            Text(value, style: AppText.title(context, size: 20)),
            Text(label, style: AppText.small(context, size: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
