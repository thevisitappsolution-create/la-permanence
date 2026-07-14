import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'content_service.dart';

/// Résultat d'un cas joué (meilleur passage conservé — cas rejouables, PRD §4).
class CaseResult {
  int bestScore;
  int maxScore;
  int stars;
  int playCount;

  CaseResult({
    required this.bestScore,
    required this.maxScore,
    required this.stars,
    required this.playCount,
  });

  Map<String, dynamic> toJson() => {
        'bestScore': bestScore,
        'maxScore': maxScore,
        'stars': stars,
        'playCount': playCount,
      };

  factory CaseResult.fromJson(Map<String, dynamic> j) => CaseResult(
        bestScore: j['bestScore'] as int,
        maxScore: j['maxScore'] as int,
        stars: j['stars'] as int,
        playCount: j['playCount'] as int,
      );
}

/// État de révision espacée d'une fiche — SM-2 simplifié (PRD §5.2 et §11).
class FicheSrs {
  double mastery; // 0.0 → 1.0
  int intervalDays;
  int nextDueEpochDay;

  FicheSrs({
    required this.mastery,
    required this.intervalDays,
    required this.nextDueEpochDay,
  });

  Map<String, dynamic> toJson() => {
        'mastery': mastery,
        'intervalDays': intervalDays,
        'nextDueEpochDay': nextDueEpochDay,
      };

  factory FicheSrs.fromJson(Map<String, dynamic> j) => FicheSrs(
        mastery: (j['mastery'] as num).toDouble(),
        intervalDays: j['intervalDays'] as int,
        nextDueEpochDay: j['nextDueEpochDay'] as int,
      );
}

class Badge {
  final String id;
  final String name;
  final String description;

  const Badge(this.id, this.name, this.description);
}

const allBadges = [
  Badge('lucidite', 'Lucidité',
      'Résoudre un cas sans irrégularité — sans en inventer une.'),
  Badge('sans_faute', 'Sans faute', 'Terminer un cas avec un score parfait.'),
  Badge('juste_prix', 'Juste Prix',
      'Estimer correctement toutes les sanctions d\'un cas.'),
  Badge('serie_3', 'L\'assidu', 'Jouer ou réviser 3 jours d\'affilée.'),
];

/// Grades (PRD §5.1) : stagiaire → collaborateur → avocat → ténor du barreau.
class Grade {
  final String name;
  final int xpMin;

  const Grade(this.name, this.xpMin);
}

const grades = [
  Grade('Stagiaire', 0),
  Grade('Collaborateur', 80),
  Grade('Avocat', 200),
  Grade('Ténor du barreau', 400),
];

int _epochDay(DateTime d) => DateTime.utc(d.year, d.month, d.day)
    .millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

/// Progression du joueur — profil local d'abord (PRD §5.3), la synchronisation
/// cloud viendra avec les comptes (P2).
class ProgressService extends ChangeNotifier {
  static const _storageKey = 'progress_v1';

  final SharedPreferences _prefs;

  final Map<String, CaseResult> caseResults = {};
  final Set<String> unlockedFicheIds = {};
  final Set<String> badgeIds = {};
  final Map<String, FicheSrs> srs = {};
  int xp = 0;
  int streak = 0;
  int _lastActiveDay = 0;
  int _reviewsDoneToday = 0;
  int _reviewsDay = 0;
  bool disclaimerAccepted = false;

  ProgressService(this._prefs) {
    _loadFromPrefs();
  }

  // ---------------------------------------------------------------- lecture

  Grade get grade =>
      grades.lastWhere((g) => xp >= g.xpMin, orElse: () => grades.first);

  Grade? get nextGrade {
    final i = grades.indexOf(grade);
    return i + 1 < grades.length ? grades[i + 1] : null;
  }

  int get totalStars =>
      caseResults.values.fold(0, (sum, r) => sum + r.stars);

  int get casesSolved => caseResults.length;

  CaseResult? resultOf(String caseId) => caseResults[caseId];

  bool hasBadge(String id) => badgeIds.contains(id);

  int get reviewsDoneToday =>
      _reviewsDay == _epochDay(DateTime.now()) ? _reviewsDoneToday : 0;

  static const dailyReviewGoal = 3;

  double masteryOf(String ficheId) => srs[ficheId]?.mastery ?? 0;

  /// Jauges de maîtrise par thème (PRD §5.2).
  Map<String, double> masteryByTheme(ContentService content) {
    final byTheme = <String, List<double>>{};
    for (final id in unlockedFicheIds) {
      final fiche = content.fiches[id];
      if (fiche == null) continue;
      byTheme.putIfAbsent(fiche.theme, () => []).add(masteryOf(id));
    }
    return byTheme.map((theme, values) =>
        MapEntry(theme, values.reduce((a, b) => a + b) / values.length));
  }

  /// Les fiches dues aujourd'hui, les moins maîtrisées d'abord.
  List<Fiche> dueFiches(ContentService content) {
    final today = _epochDay(DateTime.now());
    final due = unlockedFicheIds
        .map((id) => content.fiches[id])
        .whereType<Fiche>()
        .where((f) => (srs[f.id]?.nextDueEpochDay ?? 0) <= today)
        .toList()
      ..sort((a, b) => masteryOf(a.id).compareTo(masteryOf(b.id)));
    return due;
  }

  // ---------------------------------------------------------------- écriture

  Future<void> acceptDisclaimer() async {
    disclaimerAccepted = true;
    await _save();
    notifyListeners();
  }

  /// Enregistre un passage sur un cas (meilleur score conservé).
  Future<List<String>> recordCaseResult({
    required CaseFile caseFile,
    required int score,
    required int maxScore,
    required int stars,
    required bool perfect,
    required bool allSanctionsCorrect,
    required bool lucidityEarned,
  }) async {
    final existing = caseResults[caseFile.id];
    final isFirstSolve = existing == null;
    if (existing == null) {
      caseResults[caseFile.id] = CaseResult(
        bestScore: score,
        maxScore: maxScore,
        stars: stars,
        playCount: 1,
      );
    } else {
      existing.playCount++;
      existing.bestScore = max(existing.bestScore, score);
      existing.stars = max(existing.stars, stars);
    }

    // XP : score + bonus d'étoiles, versé à chaque passage — la révision
    // par le rejeu est encouragée (PRD §5.1), à moitié après le premier.
    final gained = score * 2 + stars * 4;
    xp += isFirstSolve ? gained : (gained / 2).round();

    final newBadges = <String>[];
    void earn(String id) {
      if (badgeIds.add(id)) newBadges.add(id);
    }

    if (perfect) earn('sans_faute');
    if (allSanctionsCorrect && caseFile.sanctions.isNotEmpty) earn('juste_prix');
    if (lucidityEarned) earn('lucidite');

    // Déblocage des fiches du cas dans le Mémo (PRD §5.2).
    final today = _epochDay(DateTime.now());
    for (final ficheId in caseFile.ficheIds) {
      if (unlockedFicheIds.add(ficheId)) {
        srs[ficheId] = FicheSrs(
          mastery: 0.3,
          intervalDays: 1,
          nextDueEpochDay: today + 1,
        );
      }
    }

    _touchStreak();
    if (streak >= 3) earn('serie_3');

    await _save();
    notifyListeners();
    return newBadges;
  }

  /// Révision espacée, SM-2 simplifié : la maîtrise monte et l'intervalle
  /// double quand on réussit ; tout retombe quand on échoue.
  Future<void> answerReview(String ficheId, bool correct) async {
    final today = _epochDay(DateTime.now());
    final state = srs[ficheId] ??
        FicheSrs(mastery: 0.3, intervalDays: 1, nextDueEpochDay: today);
    if (correct) {
      state.mastery = min(1, state.mastery + 0.15);
      state.intervalDays = min(30, state.intervalDays * 2);
    } else {
      state.mastery = max(0, state.mastery - 0.2);
      state.intervalDays = 1;
    }
    state.nextDueEpochDay = today + state.intervalDays;
    srs[ficheId] = state;

    if (_reviewsDay != today) {
      _reviewsDay = today;
      _reviewsDoneToday = 0;
    }
    _reviewsDoneToday++;

    _touchStreak();
    if (streak >= 3) badgeIds.add('serie_3');

    await _save();
    notifyListeners();
  }

  void _touchStreak() {
    final today = _epochDay(DateTime.now());
    if (_lastActiveDay == today) return;
    streak = (_lastActiveDay == today - 1) ? streak + 1 : 1;
    _lastActiveDay = today;
  }

  // ------------------------------------------------------------ persistance

  void _loadFromPrefs() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      xp = (j['xp'] as int?) ?? 0;
      streak = (j['streak'] as int?) ?? 0;
      _lastActiveDay = (j['lastActiveDay'] as int?) ?? 0;
      _reviewsDoneToday = (j['reviewsDoneToday'] as int?) ?? 0;
      _reviewsDay = (j['reviewsDay'] as int?) ?? 0;
      disclaimerAccepted = (j['disclaimerAccepted'] as bool?) ?? false;
      unlockedFicheIds.addAll(((j['fiches'] as List?) ?? []).cast<String>());
      badgeIds.addAll(((j['badges'] as List?) ?? []).cast<String>());
      ((j['caseResults'] as Map?) ?? {}).forEach((k, v) {
        caseResults[k as String] =
            CaseResult.fromJson((v as Map).cast<String, dynamic>());
      });
      ((j['srs'] as Map?) ?? {}).forEach((k, v) {
        srs[k as String] =
            FicheSrs.fromJson((v as Map).cast<String, dynamic>());
      });
    } catch (_) {
      // Profil corrompu : on repart de zéro plutôt que d'empêcher le lancement.
    }
  }

  Future<void> _save() async {
    await _prefs.setString(
      _storageKey,
      jsonEncode({
        'xp': xp,
        'streak': streak,
        'lastActiveDay': _lastActiveDay,
        'reviewsDoneToday': _reviewsDoneToday,
        'reviewsDay': _reviewsDay,
        'disclaimerAccepted': disclaimerAccepted,
        'fiches': unlockedFicheIds.toList(),
        'badges': badgeIds.toList(),
        'caseResults':
            caseResults.map((k, v) => MapEntry(k, v.toJson())),
        'srs': srs.map((k, v) => MapEntry(k, v.toJson())),
      }),
    );
  }
}
