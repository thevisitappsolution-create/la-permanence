import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/content_service.dart';
import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/client_avatar.dart';
import '../widgets/tampon.dart';
import '../widgets/ui.dart';
import 'fiche_detail_screen.dart';

/// Le Mémo du droit (PRD §5.2) : fiches débloquées, jauges de maîtrise par
/// thème et recherche plein texte — l'app reste utile face à une situation
/// réelle, même hors du jeu.
class MemoScreen extends StatefulWidget {
  const MemoScreen({super.key});

  @override
  State<MemoScreen> createState() => _MemoScreenState();
}

class _MemoScreenState extends State<MemoScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final content = context.read<ContentService>();
    final progress = context.watch<ProgressService>();
    final colors = AppColors.of(context);

    final unlocked = progress.unlockedFicheIds;
    final query = _query.trim().toLowerCase();
    final searching = query.isNotEmpty;

    final allFiches = content.fiches.values.toList();
    final byTheme = <String, List<Fiche>>{};
    for (final fiche in allFiches) {
      byTheme.putIfAbsent(fiche.theme, () => []).add(fiche);
    }
    final mastery = progress.masteryByTheme(content);

    List<Fiche> searchResults = [];
    if (searching) {
      searchResults = allFiches
          .where((f) => unlocked.contains(f.id) && f.searchBlob.contains(query))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mémo du droit')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: AppText.body(context),
            decoration: InputDecoration(
              hintText: 'Rechercher (« caution salaire », « CDD », « grossesse »…)',
              hintStyle: AppText.small(context, size: 14),
              prefixIcon: Icon(Icons.search, color: colors.inkSoft),
              filled: true,
              fillColor: colors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.kraftDeep),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.kraftDeep.withValues(alpha: 0.5)),
              ),
            ),
          ),
          if (searching) ...[
            const SizedBox(height: 14),
            if (searchResults.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: TamponBubble(
                  text: unlocked.isEmpty
                      ? 'Ton Mémo est vide : résous des cas pour débloquer des fiches, elles deviendront cherchables ici.'
                      : 'Rien trouvé dans tes fiches débloquées. Essaie un autre mot, ou débloque de nouvelles fiches en résolvant des cas.',
                  expression: TamponExpression.reflexion,
                ),
              )
            else
              ...searchResults.map((f) => _FicheTile(fiche: f, unlocked: true)),
          ] else ...[
            if (unlocked.isEmpty) ...[
              const SizedBox(height: 14),
              TamponBubble(
                text:
                    'Ici, je range tout ce que tu apprends : une fiche par règle de droit, avec l\'article exact, ce que ça coûte à l\'employeur, et qui contacter en vrai. Résous ton premier cas pour commencer la collection !',
                expression: TamponExpression.lecture,
              ),
            ],
            if (mastery.isNotEmpty) ...[
              const SectionTitle('Maîtrise par thème'),
              PaperCard(
                child: Column(
                  children: mastery.entries
                      .map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: MasteryGauge(value: e.value, label: e.key),
                          ))
                      .toList(),
                ),
              ),
            ],
            for (final theme in byTheme.keys.toList()..sort()) ...[
              SectionTitle(theme),
              ...byTheme[theme]!.map((f) => _FicheTile(fiche: f, unlocked: unlocked.contains(f.id))),
            ],
          ],
        ],
      ),
    );
  }
}

class _FicheTile extends StatelessWidget {
  final Fiche fiche;
  final bool unlocked;

  const _FicheTile({required this.fiche, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final content = context.read<ContentService>();
    final progress = context.read<ProgressService>();
    final colors = AppColors.of(context);
    final caseFile = content.caseById(fiche.caseId);
    final character = content.characterOf(caseFile);

    if (!unlocked) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PaperCard(
          child: Row(
            children: [
              Icon(Icons.lock_outline, color: colors.inkSoft),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fiche.title,
                        style: AppText.bodyStrong(context).copyWith(color: colors.inkSoft)),
                    const SizedBox(height: 3),
                    Text(
                      'Résous « ${caseFile.title} » avec ${character.name} pour débloquer cette fiche.',
                      style: AppText.small(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PaperCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => FicheDetailScreen(fiche: fiche)),
        ),
        child: Row(
          children: [
            // Ancrage mémoriel : « la fiche de Léa » (PRD §6.3).
            ClientAvatar(character: character, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fiche.title, style: AppText.bodyStrong(context)),
                  const SizedBox(height: 3),
                  Text(fiche.article, style: AppText.small(context)),
                  const SizedBox(height: 6),
                  MasteryGauge(value: progress.masteryOf(fiche.id)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colors.inkSoft),
          ],
        ),
      ),
    );
  }
}
