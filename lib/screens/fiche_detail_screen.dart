import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../services/content_service.dart';
import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/client_avatar.dart';
import '../widgets/ui.dart';

/// Fiche du Mémo (PRD §5.2) : intitulé vulgarisé, article exact, bloc
/// « Ce que ça coûte », lien Légifrance, contacts utiles, date de vérification.
class FicheDetailScreen extends StatelessWidget {
  final Fiche fiche;

  const FicheDetailScreen({super.key, required this.fiche});

  @override
  Widget build(BuildContext context) {
    final content = context.read<ContentService>();
    final progress = context.watch<ProgressService>();
    final colors = AppColors.of(context);
    final caseFile = content.caseById(fiche.caseId);
    final character = content.characterOf(caseFile);

    return Scaffold(
      appBar: AppBar(title: Text(fiche.theme)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.kraft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_outlined, size: 16, color: colors.ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Vérifié le ${fiche.verifiedOn} · Information pédagogique, pas un conseil juridique.',
                    style: AppText.small(context, size: 11.5).copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(fiche.title, style: AppText.display(context, size: 26)),
          const SizedBox(height: 10),
          Row(children: [ArticlePill(fiche.article)]),
          const SizedBox(height: 14),
          Text(fiche.summary, style: AppText.body(context, size: 16)),
          const SizedBox(height: 10),
          MasteryGauge(value: progress.masteryOf(fiche.id), label: 'Maîtrise'),
          const SectionTitle('Ce que ça coûte'),
          PaperCard(
            child: Column(
              children: [
                _costRow(context, Icons.euro, 'Réparation au salarié', fiche.cost.reparation),
                const Divider(height: 20),
                _costRow(context, Icons.receipt_long, 'Amende', fiche.cost.amende),
                const Divider(height: 20),
                _costRow(context, Icons.gavel, 'Pénal', fiche.cost.penal),
              ],
            ),
          ),
          const SectionTitle('Contacts utiles'),
          ...fiche.contacts.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.support_agent, size: 18, color: colors.verdictGreen),
                    const SizedBox(width: 8),
                    Expanded(child: Text(c, style: AppText.body(context, size: 14))),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.ink,
              side: BorderSide(color: colors.kraftDeep),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () => launchUrl(
              Uri.parse(fiche.legifranceUrl),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Lire le texte sur Légifrance'),
          ),
          const SectionTitle('Origine'),
          PaperCard(
            child: Row(
              children: [
                ClientAvatar(character: character, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Fiche débloquée avec ${character.name}, dans « ${caseFile.title} ».',
                    style: AppText.body(context, size: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _costRow(BuildContext context, IconData icon, String label, String value) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.stampRed),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: AppText.label(context, size: 10.5)),
              const SizedBox(height: 3),
              Text(value, style: AppText.body(context, size: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
