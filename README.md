# La Permanence

Le jeu mobile qui apprend aux Français à connaître leurs droits — prototype Flutter conforme au [PRD](prd.md) (phase P1 de la roadmap).

**🎮 Essayer la bêta (sur téléphone, dans le navigateur) : https://thevisitappsolution-create.github.io/la-permanence/**

## Ce que contient ce prototype

- **Boucle de jeu complète en 6 phases** (PRD §4) : récit du client → interrogatoire (3 points d'action) → analyse des faits → fondement juridique (ou phase Conseil sur le cas expert) → estimation des sanctions → verdict tamponné.
- **Les 5 cas pilotes de l'annexe A** (A1 à A5), au gabarit JSON du §8.2 : Léa, Karim, Nadia, Julie, Thomas — dont le cas « zéro irrégularité » avec badge Lucidité et option frauduleuse à refuser.
- **Mémo du droit** (§5.2) : 9 fiches avec article exact, bloc « Ce que ça coûte », contacts réels, lien Légifrance, recherche plein texte, jauges de maîtrise par thème.
- **Révision espacée** type SM-2 simplifié : 3 rappels de cas par jour, apportés par Tampon.
- **Progression** (§5.1) : XP, grades (stagiaire → ténor du barreau), étoiles, badges, série de jours.
- **Direction artistique** « dossier judiciaire moderne » (§7) : papier crème / encre bleu nuit / rouge tampon, Fraunces pour la voix des clients (italique), Outfit pour l'UI, mode sombre, tampon LÉGAL/ILLÉGAL animé avec retour haptique.
- **Conformité** (§10) : disclaimer « information ≠ conseil » au premier lancement, renvois systématiques vers les ressources réelles, dates de vérification sur chaque fiche. Profil 100 % local (pas de compte, pas de pub, pas de traceur).

## Lancer le projet

```bash
flutter pub get
flutter test          # 4 tests, dont un parcours complet du cas A1
flutter run -d chrome # aperçu immédiat dans le navigateur
```

## Tester sur iPhone

Un build iOS exige un Mac avec Xcode (contrainte Apple, quel que soit le framework) :

```bash
# Sur un Mac :
flutter run -d <iphone-branché>       # test direct
flutter build ipa                     # archive pour TestFlight / App Store
```

Sans Mac :
- **Codemagic** ou **GitHub Actions (runner macOS)** compilent l'IPA dans le cloud et peuvent pousser vers TestFlight ;
- en attendant, `flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080` permet d'ouvrir l'app dans Safari sur l'iPhone (même Wi-Fi), y compris en plein écran via « Ajouter à l'écran d'accueil ».

## Structure

```
assets/content/         cas (JSON, gabarit PRD §8.2), fiches, personnages
lib/
  theme.dart            DA §7 (couleurs, typos, clair/sombre)
  models/               gabarit de cas + fiches
  services/             chargement du contenu, progression + SRS (local)
  game/case_session.dart  état d'une partie, scoring §4
  widgets/              Tampon (mascotte), tampon verdict, avatars, UI
  screens/              cabinet, boucle de jeu (6 phases), Mémo, révision, profil
```

## Avant toute publication

- Faire **valider chaque cas et chaque fiche par un juriste partenaire** (pipeline PRD §10) — les contenus sont rédigés d'après les fondements de l'annexe A mais non relus à ce stade.
- Remplacer les avatars et la mascotte dessinés par code par les assets illustrés (brief annexe B).
- Les polices Fraunces et Outfit sont sous licence OFL : joindre les fichiers de licence à la distribution.
