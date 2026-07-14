import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:la_permanence/main.dart';
import 'package:la_permanence/services/content_service.dart';

/// Fait défiler la liste visible jusqu'à [finder], puis tape dessus.
Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
  final scrollable = find.byType(Scrollable).hitTestable().first;
  await tester.dragUntilVisible(finder, scrollable, const Offset(0, -120));
  // dragUntilVisible s'arrête dès que l'élément est construit (cacheExtent) :
  // il peut être encore hors écran — on l'amène réellement dans la fenêtre.
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Parcours complet du cas A1, au format iPhone', (tester) async {
    // Taille logique d'un iPhone 15 : 393 × 852 points.
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final content = ContentService();
    await content.load();

    await tester.pumpWidget(LaPermanenceApp(content: content, prefs: prefs));
    await tester.pumpAndSettle();

    // Disclaimer du premier lancement (PRD §10).
    expect(find.text('Avant de commencer'), findsOneWidget);
    await scrollAndTap(tester, find.text("J'ai compris"));
    expect(find.text('Avant de commencer'), findsNothing);

    // Cabinet : ouvrir le premier dossier.
    await scrollAndTap(tester, find.text('La mise en place'));

    // Phase 1 — le client.
    expect(find.textContaining('premier vrai boulot'), findsOneWidget);
    await scrollAndTap(tester, find.text("Commencer l'interrogatoire"));

    // Phase 2 — interrogatoire : 2 questions clés + 1 fausse piste (3 PA).
    await scrollAndTap(tester,
        find.text('Décris-moi ta journée type, de ton arrivée à ton départ.'));
    await scrollAndTap(tester,
        find.text('Montre-moi ta fiche de paie. Y a-t-il des retenues ?'));
    await scrollAndTap(tester, find.text('Ton patron te crie souvent dessus ?'));
    await scrollAndTap(tester, find.text("Passer à l'analyse"));

    // Phase 3 — analyse : retenir les 2 faits illégaux.
    await scrollAndTap(tester, find.textContaining('30 minutes de « mise en place »'));
    await scrollAndTap(tester, find.textContaining('Retenue mensuelle de 50'));
    await scrollAndTap(tester, find.text('Valider ma sélection (2)'));
    expect(find.text('Bien vu'), findsNWidgets(3));
    await scrollAndTap(tester, find.text('Continuer'));

    // Phase 4 — fondements corrects pour les 2 irrégularités.
    await scrollAndTap(tester,
        find.textContaining('Tout temps où le salarié est à la disposition'));
    await scrollAndTap(tester, find.text('Irrégularité suivante'));
    await scrollAndTap(tester,
        find.textContaining('Les amendes et autres sanctions pécuniaires'));
    await scrollAndTap(tester, find.text('Continuer'));

    // Phase 5 — sanctions : les 3 bons ordres de grandeur.
    await scrollAndTap(tester, find.text('3 ans'));
    await scrollAndTap(tester, find.text('Question suivante'));
    await scrollAndTap(tester, find.text("3 750 € d'amende"));
    await scrollAndTap(tester, find.text('Question suivante'));
    await scrollAndTap(tester, find.text("45 000 € d'amende et 3 ans de prison"));
    await scrollAndTap(tester, find.text('Rendre le verdict'));

    // Phase 6 — verdict : tampon ILLÉGAL, score parfait, badges.
    expect(find.text('ILLÉGAL'), findsOneWidget);
    expect(find.text('11 / 11'), findsOneWidget);
    // Les noms de badges existent aussi dans l'onglet Profil (IndexedStack).
    expect(find.text('Sans faute'), findsWidgets);
    expect(find.text('Juste Prix'), findsWidgets);
    await scrollAndTap(tester, find.text('Retour au cabinet'));

    // Retour cabinet : le dossier résolu propose « Rejouer » (la liste peut
    // être restée défilée : on remonte jusqu'à la carte du cas A1).
    final cabinetList = find.byType(Scrollable).hitTestable().first;
    await tester.dragUntilVisible(
        find.text('Rejouer'), cabinetList, const Offset(0, 300));
    expect(find.text('Rejouer'), findsOneWidget);

    // Mémo : la fiche débloquée est consultable, avec le bloc des coûts.
    await tester.tap(find.text('Mémo'));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Le temps de travail effectif'));
    expect(find.text('CE QUE ÇA COÛTE'), findsOneWidget);
    expect(find.textContaining('45 000 €'), findsWidgets);
  });
}
