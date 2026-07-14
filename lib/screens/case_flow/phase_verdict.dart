import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../services/content_service.dart';
import '../../services/progress_service.dart';
import '../../theme.dart';
import '../../widgets/client_avatar.dart';
import '../../widgets/stamp.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';
import '../fiche_detail_screen.dart';

/// Phase 6 — Verdict : coup de tampon, issue de l'affaire réelle qui a
/// inspiré le cas, score, badges et fiches débloquées (PRD §4).
class PhaseVerdict extends StatefulWidget {
  const PhaseVerdict({super.key});

  @override
  State<PhaseVerdict> createState() => _PhaseVerdictState();
}

class _PhaseVerdictState extends State<PhaseVerdict> {
  List<String> _newBadges = [];
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _record());
  }

  Future<void> _record() async {
    if (_recorded) return;
    _recorded = true;
    final session = context.read<CaseSession>();
    final progress = context.read<ProgressService>();
    final badges = await progress.recordCaseResult(
      caseFile: session.caseFile,
      score: session.score,
      maxScore: session.maxScore,
      stars: session.stars,
      perfect: session.perfect,
      allSanctionsCorrect: session.allSanctionsCorrect,
      lucidityEarned: session.lucidityEarned,
    );
    if (mounted) setState(() => _newBadges = badges);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final content = context.read<ContentService>();
    final colors = AppColors.of(context);
    final caseFile = session.caseFile;
    final verdict = caseFile.verdict;
    final legal = verdict.outcome == 'legal';
    final character = content.characterOf(caseFile);
    final fiches = content.fichesOfCase(caseFile);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // Le coup de tampon — moment signature (PRD §3).
        PaperCard(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              VerdictStamp(text: verdict.stampText, legal: legal),
              const SizedBox(height: 18),
              ClientAvatar(
                character: character,
                // Le client est soulagé si son dossier tient ; sinon il
                // encaisse la leçon (PRD §6.3 : l'expression suit la phase).
                expression: legal ? ClientExpression.inquiet : ClientExpression.soulage,
                size: 52,
              ),
              const SizedBox(height: 6),
              Text(character.name, style: AppText.small(context)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TamponBubble(
          text: session.stars == 3
              ? 'Sans bavure ! ${session.score} points sur ${session.maxScore}. Le barreau t\'attend.'
              : session.stars == 2
                  ? 'Bon travail : ${session.score} points sur ${session.maxScore}. Rejoue le cas pour viser le sans-faute.'
                  : 'Dossier terminé : ${session.score} points sur ${session.maxScore}. Rejoue-le, les pièges ne t\'auront pas deux fois.',
          expression: session.stars == 3 ? TamponExpression.victoire : TamponExpression.accueil,
        ),
        const SizedBox(height: 14),
        PaperCard(
          child: Column(
            children: [
              StarsRow(earned: session.stars, size: 34),
              const SizedBox(height: 10),
              _scoreRow(context, 'Questions clés', session.questionsScore, session.questionsMax),
              _scoreRow(context, 'Faits triés', session.factsScore, session.factsMax),
              _scoreRow(context, caseFile.conseil != null ? 'Conseil' : 'Fondements', session.foundationsScore, session.foundationsMax),
              if (session.sanctionsMax > 0)
                _scoreRow(context, 'Sanctions estimées', session.sanctionsScore, session.sanctionsMax),
              const Divider(height: 18),
              _scoreRow(context, 'Total', session.score, session.maxScore, strong: true),
            ],
          ),
        ),
        if (_newBadges.isNotEmpty) ...[
          const SectionTitle('Badges gagnés'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _newBadges.map((id) {
              final badge = allBadges.firstWhere((b) => b.id == id);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.gold),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.military_tech, size: 18, color: colors.gold),
                    const SizedBox(width: 6),
                    Text(badge.name, style: AppText.bodyStrong(context, size: 13)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        const SectionTitle('L\'affaire réelle'),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(verdict.realCase, style: AppText.body(context)),
              const SizedBox(height: 10),
              Text(verdict.jurisprudence, style: AppText.voice(context, size: 14.5)),
              const SizedBox(height: 10),
              ...caseFile.sources.map((s) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${s.ref} — vérifié le ${s.verifiedOn}',
                      style: AppText.small(context, size: 11.5),
                    ),
                  )),
            ],
          ),
        ),
        const SectionTitle('Fiches débloquées dans ton Mémo'),
        ...fiches.map((fiche) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaperCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => FicheDetailScreen(fiche: fiche)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.menu_book, color: colors.stampRed, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(fiche.title, style: AppText.bodyStrong(context)),
                          const SizedBox(height: 3),
                          Text(fiche.article, style: AppText.small(context)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: colors.inkSoft),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 6),
        Text(
          'La Permanence fait de l\'information juridique pédagogique, pas du conseil. '
          'Face à une situation réelle, utilise les contacts des fiches du Mémo.',
          style: AppText.small(context, size: 11.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'Retour au cabinet',
          icon: Icons.home_outlined,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _scoreRow(BuildContext context, String label, int score, int maxScore, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: strong ? AppText.bodyStrong(context) : AppText.body(context, size: 14)),
          ),
          Text('$score / $maxScore', style: strong ? AppText.bodyStrong(context) : AppText.body(context, size: 14)),
        ],
      ),
    );
  }
}
