import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../game/case_session.dart';
import '../../models/models.dart';
import '../../services/content_service.dart';
import '../../theme.dart';
import '../../widgets/client_avatar.dart';
import '../../widgets/tampon.dart';
import '../../widgets/ui.dart';
import 'phase_analyse.dart';
import 'phase_fondement.dart';
import 'phase_interrogatoire.dart';
import 'phase_sanction.dart';
import 'phase_verdict.dart';

/// Écran hôte de la boucle de jeu en 6 phases (PRD §4).
class CaseFlowScreen extends StatelessWidget {
  final CaseFile caseFile;

  const CaseFlowScreen({super.key, required this.caseFile});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CaseSession(caseFile),
      child: const _CaseFlowScaffold(),
    );
  }
}

class _CaseFlowScaffold extends StatelessWidget {
  const _CaseFlowScaffold();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final colors = AppColors.of(context);

    return PopScope(
      canPop: session.phase == Phase.verdict || session.phase == Phase.client,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final quit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: colors.card,
            title: Text('Abandonner le dossier ?', style: AppText.title(ctx)),
            content: Text(
              'Ta progression sur ce cas sera perdue. Le client attendra ton retour.',
              style: AppText.body(ctx),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Rester'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Abandonner'),
              ),
            ],
          ),
        );
        if (quit == true && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(session.caseFile.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: DifficultyChip(session.caseFile.difficulty),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _PhaseStepper(phase: session.phase, caseFile: session.caseFile),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey(session.phase),
                  child: switch (session.phase) {
                    Phase.client => const PhaseClient(),
                    Phase.interrogatoire => const PhaseInterrogatoire(),
                    Phase.analyse => const PhaseAnalyse(),
                    Phase.fondement => const PhaseFondement(),
                    Phase.conseil => const PhaseConseil(),
                    Phase.sanction => const PhaseSanction(),
                    Phase.verdict => const PhaseVerdict(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseStepper extends StatelessWidget {
  final Phase phase;
  final CaseFile caseFile;

  const _PhaseStepper({required this.phase, required this.caseFile});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isConseil = caseFile.conseil != null && caseFile.irregularities.isEmpty;
    final steps = [
      (Phase.client, 'Client'),
      (Phase.interrogatoire, 'Questions'),
      (Phase.analyse, 'Analyse'),
      (isConseil ? Phase.conseil : Phase.fondement, isConseil ? 'Conseil' : 'Fondement'),
      (Phase.sanction, 'Sanction'),
      (Phase.verdict, 'Verdict'),
    ];
    final currentIndex = steps.indexWhere((s) =>
        s.$1 == phase ||
        (phase == Phase.conseil && s.$1 == Phase.fondement) ||
        (phase == Phase.fondement && s.$1 == Phase.conseil));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: i <= currentIndex ? colors.stampRed : colors.kraft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    steps[i].$2,
                    style: AppText.small(context, size: 10).copyWith(
                      color: i == currentIndex ? colors.ink : colors.inkSoft,
                      fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (i < steps.length - 1) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

/// Phase 1 — Le client : récit oral, subjectif, en serif italique (PRD §4).
class PhaseClient extends StatelessWidget {
  const PhaseClient({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CaseSession>();
    final content = context.read<ContentService>();
    final character = content.characterOf(session.caseFile);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TamponBubble(
          text:
              'Un nouveau client t\'attend : ${character.name}, ${character.age} ans, ${character.job.toLowerCase()}. Écoute d\'abord son récit — tu poseras tes questions ensuite.',
          expression: TamponExpression.accueil,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            ClientAvatar(character: character, expression: ClientExpression.inquiet, size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(character.name, style: AppText.title(context)),
                  Text('${character.age} ans · ${character.job}', style: AppText.small(context)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PaperCard(
          padding: const EdgeInsets.all(18),
          child: Text('« ${session.caseFile.recit} »', style: AppText.voice(context)),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Commencer l\'interrogatoire',
          icon: Icons.question_answer_outlined,
          onPressed: () => session.goTo(session.nextPhase),
        ),
      ],
    );
  }
}
