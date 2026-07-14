import 'package:flutter/material.dart';

/// Direction artistique « dossier judiciaire moderne » (PRD §7).
class AppColors {
  final Color paper; // fond
  final Color paperDim; // fond secondaire
  final Color ink; // encre bleu nuit
  final Color inkSoft; // encre atténuée
  final Color stampRed; // rouge tampon — ILLÉGAL, alertes, actifs
  final Color verdictGreen; // vert verdict — LÉGAL, réussite
  final Color gold; // or — étoiles
  final Color kraft; // kraft — onglets, avatars
  final Color kraftDeep; // kraft plus soutenu (contours)
  final Color card; // surface des cartes

  const AppColors({
    required this.paper,
    required this.paperDim,
    required this.ink,
    required this.inkSoft,
    required this.stampRed,
    required this.verdictGreen,
    required this.gold,
    required this.kraft,
    required this.kraftDeep,
    required this.card,
  });

  static const light = AppColors(
    paper: Color(0xFFF6F1E7),
    paperDim: Color(0xFFEFE8D8),
    ink: Color(0xFF1E2B45),
    inkSoft: Color(0xFF5A6478),
    stampRed: Color(0xFFC24A2E),
    verdictGreen: Color(0xFF2E7D5B),
    gold: Color(0xFFC99B3F),
    kraft: Color(0xFFE8DCC3),
    kraftDeep: Color(0xFFCDBD9C),
    card: Color(0xFFFDFAF3),
  );

  /// Mode sombre : « encre de nuit / papier gris-bleu » (PRD §7).
  static const dark = AppColors(
    paper: Color(0xFF161C2A),
    paperDim: Color(0xFF10151F),
    ink: Color(0xFFE9E4D8),
    inkSoft: Color(0xFF9AA3B5),
    stampRed: Color(0xFFD96A4E),
    verdictGreen: Color(0xFF4CA37D),
    gold: Color(0xFFD4AC5C),
    kraft: Color(0xFF2A3247),
    kraftDeep: Color(0xFF3D4763),
    card: Color(0xFF1E2637),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Typographies (PRD §7) : Fraunces = la « voix » (titres, paroles des
/// clients en italique) ; Outfit = l'interface (faits, articles, UI).
class AppText {
  static const _frauncesAxes = [
    FontVariation('opsz', 40),
    FontVariation('SOFT', 0),
    FontVariation('WONK', 0),
  ];

  static TextStyle display(BuildContext c, {double size = 28}) => TextStyle(
        fontFamily: 'Fraunces',
        fontSize: size,
        height: 1.15,
        color: AppColors.of(c).ink,
        fontWeight: FontWeight.w600,
        fontVariations: const [..._frauncesAxes, FontVariation('wght', 620)],
      );

  static TextStyle title(BuildContext c, {double size = 20}) => TextStyle(
        fontFamily: 'Fraunces',
        fontSize: size,
        height: 1.2,
        color: AppColors.of(c).ink,
        fontWeight: FontWeight.w600,
        fontVariations: const [..._frauncesAxes, FontVariation('wght', 580)],
      );

  /// Paroles des clients : serif expressive en italique — la distinction
  /// cognitive subjectif/objectif du PRD.
  static TextStyle voice(BuildContext c, {double size = 17}) => TextStyle(
        fontFamily: 'Fraunces',
        fontStyle: FontStyle.italic,
        fontSize: size,
        height: 1.45,
        color: AppColors.of(c).ink,
        fontVariations: const [..._frauncesAxes, FontVariation('wght', 460)],
      );

  static TextStyle body(BuildContext c, {double size = 15}) => TextStyle(
        fontFamily: 'Outfit',
        fontSize: size,
        height: 1.4,
        color: AppColors.of(c).ink,
        fontVariations: const [FontVariation('wght', 400)],
      );

  static TextStyle bodyStrong(BuildContext c, {double size = 15}) => TextStyle(
        fontFamily: 'Outfit',
        fontSize: size,
        height: 1.35,
        color: AppColors.of(c).ink,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
      );

  static TextStyle small(BuildContext c, {double size = 12.5}) => TextStyle(
        fontFamily: 'Outfit',
        fontSize: size,
        height: 1.35,
        color: AppColors.of(c).inkSoft,
        fontVariations: const [FontVariation('wght', 400)],
      );

  static TextStyle label(BuildContext c, {double size = 11.5}) => TextStyle(
        fontFamily: 'Outfit',
        fontSize: size,
        letterSpacing: 1.1,
        color: AppColors.of(c).inkSoft,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 620)],
      );
}

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: 'Outfit',
    scaffoldBackgroundColor: colors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.ink,
      brightness: brightness,
      surface: colors.paper,
      primary: brightness == Brightness.dark ? const Color(0xFFAEB9D6) : colors.ink,
      secondary: colors.stampRed,
    ),
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: colors.paper,
      foregroundColor: colors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 22,
        color: colors.ink,
        fontWeight: FontWeight.w600,
        fontVariations: const [
          FontVariation('opsz', 40),
          FontVariation('wght', 600),
        ],
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.paperDim,
      indicatorColor: colors.kraft,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: colors.ink)),
      labelTextStyle: WidgetStatePropertyAll(TextStyle(
        fontFamily: 'Outfit',
        fontSize: 12,
        color: colors.ink,
        fontVariations: const [FontVariation('wght', 500)],
      )),
    ),
    dividerColor: colors.kraftDeep.withValues(alpha: 0.5),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.ink,
      contentTextStyle: TextStyle(fontFamily: 'Outfit', color: colors.paper),
    ),
  );
}
