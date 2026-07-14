import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/progress_service.dart';
import '../theme.dart';
import '../widgets/tampon.dart';
import '../widgets/ui.dart';

/// Disclaimer du premier lancement (PRD §10) : information ≠ conseil,
/// avec renvoi vers les ressources réelles.
Future<void> showDisclaimerDialog(BuildContext context, {required bool dismissible}) {
  return showDialog(
    context: context,
    barrierDismissible: dismissible,
    builder: (ctx) {
      final colors = AppColors.of(ctx);
      return PopScope(
        canPop: dismissible,
        child: Dialog(
          backgroundColor: colors.paper,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Tampon(expression: TamponExpression.alerte, size: 72)),
                  const SizedBox(height: 12),
                  Center(
                    child: Text('Avant de commencer',
                        style: AppText.display(ctx, size: 22), textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'La Permanence est un jeu d\'information et de pédagogie juridiques. '
                    'Ce n\'est pas un conseil juridique : chaque situation réelle est unique, '
                    'et le droit évolue.',
                    style: AppText.body(ctx),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Face à un vrai problème, contactez les ressources réelles — gratuites :',
                    style: AppText.bodyStrong(ctx),
                  ),
                  const SizedBox(height: 8),
                  for (final r in const [
                    'L\'inspection du travail (DREETS)',
                    'Le Défenseur des droits',
                    'Les points-justice et permanences gratuites (CDAD)',
                    'Les syndicats et conseillers du salarié',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.arrow_right, size: 18, color: colors.stampRed),
                          Expanded(child: Text(r, style: AppText.body(ctx, size: 14))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Les cas du jeu sont inspirés de vraie jurisprudence et datés. '
                    'Retrouvez tous les contacts dans le Mémo et l\'onglet Profil.',
                    style: AppText.small(ctx),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'J\'ai compris',
                      icon: Icons.check,
                      onPressed: () {
                        final progress = ctx.read<ProgressService>();
                        if (!progress.disclaimerAccepted) progress.acceptDisclaimer();
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
