import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/content_service.dart';
import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/tampon.dart';
import '../widgets/ui.dart';

/// Révision quotidienne (PRD §5.2) : 3 rappels de cas apportés par Tampon —
/// des micro-situations nouvelles, jamais du par-cœur.
class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  List<(Fiche, ReviewQuestion)>? _session;
  int _index = 0;
  int _correctCount = 0;
  int? _chosen;
  bool _finished = false;

  void _start(BuildContext context) {
    final content = context.read<ContentService>();
    final progress = context.read<ProgressService>();
    final random = Random();

    final pool = progress.dueFiches(content);
    if (pool.length < ProgressService.dailyReviewGoal) {
      final others = progress.unlockedFicheIds
          .map((id) => content.fiches[id])
          .whereType<Fiche>()
          .where((f) => !pool.contains(f))
          .toList()
        ..sort((a, b) => progress.masteryOf(a.id).compareTo(progress.masteryOf(b.id)));
      pool.addAll(others);
    }
    final picked = pool.take(ProgressService.dailyReviewGoal).toList();

    setState(() {
      _session = picked
          .map((f) => (f, f.reviewQuestions[random.nextInt(f.reviewQuestions.length)]))
          .toList();
      _index = 0;
      _correctCount = 0;
      _chosen = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final colors = AppColors.of(context);

    Widget body;
    if (progress.unlockedFicheIds.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: const [
          TamponBubble(
            text:
                'Rien à réviser pour l\'instant : résous ton premier cas au cabinet, et je t\'apporterai chaque jour 3 questions pour ancrer ce que tu as appris.',
            expression: TamponExpression.sommeil,
          ),
        ],
      );
    } else if (_finished) {
      body = _buildRecap(context);
    } else if (_session == null) {
      body = _buildIntro(context, progress);
    } else {
      body = _buildQuestion(context, progress, colors);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Révision du jour')),
      body: body,
    );
  }

  Widget _buildIntro(BuildContext context, ProgressService progress) {
    final doneToday = progress.reviewsDoneToday >= ProgressService.dailyReviewGoal;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        TamponBubble(
          text: doneToday
              ? 'Révision du jour déjà faite, bravo ! Ta mémoire consolide pendant que tu dors — reviens demain. (Tu peux quand même t\'entraîner encore.)'
              : 'C\'est l\'heure de la révision ! Trois micro-situations, jamais du par-cœur : dis-moi juste ce qui est légal, illégal, ou dû.',
          expression: doneToday ? TamponExpression.sommeil : TamponExpression.lecture,
        ),
        const SizedBox(height: 20),
        Center(
          child: Tampon(
            expression: doneToday ? TamponExpression.sommeil : TamponExpression.accueil,
            size: 110,
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: doneToday ? 'S\'entraîner encore' : 'Commencer (3 questions)',
          icon: Icons.psychology,
          onPressed: () => _start(context),
        ),
        if (doneToday)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'La révision au-delà du quota quotidien sera illimitée avec Premium (PRD §9).',
              style: AppText.small(context, size: 11.5),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildQuestion(BuildContext context, ProgressService progress, AppColors colors) {
    final (fiche, question) = _session![_index];
    final answered = _chosen != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Text('QUESTION ${_index + 1} / ${_session!.length}', style: AppText.label(context)),
            const Spacer(),
            ArticlePill(fiche.theme),
          ],
        ),
        const SizedBox(height: 12),
        PaperCard(
          padding: const EdgeInsets.all(16),
          child: Text(question.question, style: AppText.voice(context, size: 16)),
        ),
        const SizedBox(height: 12),
        ...List.generate(question.options.length, (i) {
          final isChosen = _chosen == i;
          Color? border;
          if (answered && i == question.correctIndex) border = colors.verdictGreen;
          if (answered && isChosen && i != question.correctIndex) border = colors.stampRed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              onTap: answered
                  ? null
                  : () {
                      final correct = i == question.correctIndex;
                      setState(() {
                        _chosen = i;
                        if (correct) _correctCount++;
                      });
                      progress.answerReview(fiche.id, correct);
                    },
              borderColor: border,
              child: Row(
                children: [
                  Expanded(child: Text(question.options[i], style: AppText.body(context))),
                  if (answered && i == question.correctIndex)
                    Icon(Icons.check_circle, color: colors.verdictGreen, size: 20),
                  if (answered && isChosen && i != question.correctIndex)
                    Icon(Icons.cancel, color: colors.stampRed, size: 20),
                ],
              ),
            ),
          );
        }),
        if (answered) ...[
          PaperCard(
            borderColor: colors.gold.withValues(alpha: 0.6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question.explanation, style: AppText.body(context, size: 14)),
                const SizedBox(height: 6),
                Text('Fiche : ${fiche.title} · ${fiche.article}', style: AppText.small(context, size: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: _index + 1 < _session!.length ? 'Question suivante' : 'Terminer',
            icon: Icons.arrow_forward,
            onPressed: () => setState(() {
              if (_index + 1 < _session!.length) {
                _index++;
                _chosen = null;
              } else {
                _finished = true;
              }
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildRecap(BuildContext context) {
    final total = _session!.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        TamponBubble(
          text: _correctCount == total
              ? 'Sans faute : $_correctCount / $total ! Ces règles sont en train de devenir des réflexes.'
              : 'Résultat : $_correctCount / $total. Les fiches ratées reviendront plus vite — c\'est le principe de la révision espacée.',
          expression: _correctCount == total ? TamponExpression.victoire : TamponExpression.lecture,
        ),
        const SizedBox(height: 20),
        Center(
          child: Tampon(
            expression: _correctCount == total ? TamponExpression.victoire : TamponExpression.neutre,
            size: 110,
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Retour',
          icon: Icons.done,
          onPressed: () => setState(() {
            _session = null;
            _finished = false;
          }),
        ),
      ],
    );
  }
}
