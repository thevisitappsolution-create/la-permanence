import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Les 6 phases de la boucle de jeu (PRD §4). Sur les cas « expert » sans
/// irrégularité, la phase Fondement devient une phase Conseil.
enum Phase {
  client,
  interrogatoire,
  analyse,
  fondement,
  conseil,
  sanction,
  verdict,
}

/// État d'une partie sur un cas : sélections du joueur, points d'action,
/// score par phase (PRD §4 : questions clés +1, faits bons − faux positifs,
/// fondements +2, sanctions +1, converti en 1-3 étoiles).
class CaseSession extends ChangeNotifier {
  final CaseFile caseFile;

  Phase phase = Phase.client;

  // Phase 2 — interrogatoire.
  int paLeft;
  final List<String> askedQuestionIds = [];
  String? openQuestionId; // réponse actuellement affichée

  // Phase 3 — analyse.
  final Set<String> selectedFactIds = {};
  bool analysisValidated = false;

  // Phase 4 — fondement (une irrégularité à la fois).
  int currentIrregularityIndex = 0;
  final Map<String, int> foundationChoices = {};

  // Phase 4 bis — conseil.
  String? conseilChoiceId;

  // Phase 5 — sanctions (une question à la fois).
  int currentSanctionIndex = 0;
  final Map<String, int> sanctionChoices = {};

  CaseSession(this.caseFile) : paLeft = caseFile.actionPoints;

  // ------------------------------------------------------------ phase 2

  bool get canAsk => paLeft > 0;

  List<CaseFact> get revealedFacts => askedQuestionIds
      .map((id) => caseFile
          .factById(caseFile.questions.firstWhere((q) => q.id == id).revealsFactId))
      .toList();

  void ask(CaseQuestion q) {
    if (!canAsk || askedQuestionIds.contains(q.id)) return;
    paLeft--;
    askedQuestionIds.add(q.id);
    openQuestionId = q.id;
    notifyListeners();
  }

  // ------------------------------------------------------------ phase 3

  void toggleFact(String factId) {
    if (analysisValidated) return;
    if (!selectedFactIds.remove(factId)) selectedFactIds.add(factId);
    notifyListeners();
  }

  void validateAnalysis() {
    analysisValidated = true;
    notifyListeners();
  }

  /// Irrégularités effectivement repérées : seules celles dont le fait a été
  /// révélé et sélectionné passent en phase Fondement.
  List<Irregularity> get spottedIrregularities {
    final ids = revealedFacts
        .where((f) => f.illegal && selectedFactIds.contains(f.id))
        .map((f) => f.irregularityId)
        .whereType<String>()
        .toSet();
    return caseFile.irregularities.where((i) => ids.contains(i.id)).toList();
  }

  // ------------------------------------------------------------ phase 4

  Irregularity? get currentIrregularity =>
      currentIrregularityIndex < spottedIrregularities.length
          ? spottedIrregularities[currentIrregularityIndex]
          : null;

  void chooseFoundation(Irregularity irr, int optionIndex) {
    foundationChoices.putIfAbsent(irr.id, () => optionIndex);
    notifyListeners();
  }

  void nextIrregularity() {
    currentIrregularityIndex++;
    notifyListeners();
  }

  void chooseConseil(String optionId) {
    conseilChoiceId ??= optionId;
    notifyListeners();
  }

  // ------------------------------------------------------------ phase 5

  SanctionQuestion? get currentSanction =>
      currentSanctionIndex < caseFile.sanctions.length
          ? caseFile.sanctions[currentSanctionIndex]
          : null;

  void chooseSanction(SanctionQuestion s, int optionIndex) {
    sanctionChoices.putIfAbsent(s.id, () => optionIndex);
    notifyListeners();
  }

  void nextSanction() {
    currentSanctionIndex++;
    notifyListeners();
  }

  // ------------------------------------------------------------ navigation

  void goTo(Phase next) {
    phase = next;
    openQuestionId = null;
    notifyListeners();
  }

  /// Enchaînement des phases : les cas sans irrégularité sautent Fondement et
  /// Sanction (rien à fonder, rien à sanctionner) et passent par Conseil.
  Phase get nextPhase {
    switch (phase) {
      case Phase.client:
        return Phase.interrogatoire;
      case Phase.interrogatoire:
        return Phase.analyse;
      case Phase.analyse:
        if (spottedIrregularities.isNotEmpty) return Phase.fondement;
        if (caseFile.conseil != null) return Phase.conseil;
        return caseFile.sanctions.isNotEmpty ? Phase.sanction : Phase.verdict;
      case Phase.fondement:
        return caseFile.sanctions.isNotEmpty ? Phase.sanction : Phase.verdict;
      case Phase.conseil:
        return caseFile.sanctions.isNotEmpty ? Phase.sanction : Phase.verdict;
      case Phase.sanction:
        return Phase.verdict;
      case Phase.verdict:
        return Phase.verdict;
    }
  }

  // ------------------------------------------------------------ score

  int get questionsScore => askedQuestionIds
      .where((id) => caseFile.questions.firstWhere((q) => q.id == id).isKey)
      .length;

  int get questionsMax =>
      min(caseFile.actionPoints, caseFile.keyQuestionCount);

  /// Faits : +1 par fait illégal retenu, −1 par faux positif (jamais < 0).
  /// Sur un cas sans irrégularité, la bonne réponse est de ne rien retenir.
  int get factsScore {
    if (caseFile.irregularities.isEmpty && caseFile.conseil != null) {
      return selectedFactIds.isEmpty ? factsMax : 0;
    }
    final good = revealedFacts
        .where((f) => f.illegal && selectedFactIds.contains(f.id))
        .length;
    final falsePositives = revealedFacts
        .where((f) => !f.illegal && selectedFactIds.contains(f.id))
        .length;
    return max(0, good - falsePositives);
  }

  int get factsMax {
    if (caseFile.irregularities.isEmpty && caseFile.conseil != null) return 2;
    return caseFile.facts.where((f) => f.illegal).length;
  }

  int get foundationsScore {
    var score = 0;
    foundationChoices.forEach((irrId, choice) {
      final irr = caseFile.irregularities.firstWhere((i) => i.id == irrId);
      if (irr.foundations[choice].correct) score += 2;
    });
    if (caseFile.conseil != null && conseilChoiceId != null) {
      final option = caseFile.conseil!.options
          .firstWhere((o) => o.id == conseilChoiceId);
      if (option.correct) score += 2;
    }
    return score;
  }

  int get foundationsMax =>
      caseFile.irregularities.length * 2 + (caseFile.conseil != null ? 2 : 0);

  int get sanctionsScore => caseFile.sanctions
      .where((s) => sanctionChoices[s.id] == s.correctIndex)
      .length;

  int get sanctionsMax => caseFile.sanctions.length;

  int get score =>
      questionsScore + factsScore + foundationsScore + sanctionsScore;

  int get maxScore => questionsMax + factsMax + foundationsMax + sanctionsMax;

  int get stars {
    final pct = maxScore == 0 ? 0.0 : score / maxScore;
    if (pct >= 0.9) return 3;
    if (pct >= 0.6) return 2;
    return 1;
  }

  bool get perfect => score >= maxScore;

  bool get allSanctionsCorrect =>
      caseFile.sanctions.isNotEmpty && sanctionsScore == sanctionsMax;

  /// Badge Lucidité (PRD §3) : sur un cas sans irrégularité, n'avoir rien
  /// inventé et donné le bon conseil.
  bool get lucidityEarned {
    if (!caseFile.verdict.lucidityBadge) return false;
    if (selectedFactIds.isNotEmpty) return false;
    final choice = conseilChoiceId;
    if (choice == null) return caseFile.conseil == null;
    return caseFile.conseil!.options
        .firstWhere((o) => o.id == choice)
        .correct;
  }

  bool get choseFraudulentOption {
    final choice = conseilChoiceId;
    if (choice == null || caseFile.conseil == null) return false;
    return caseFile.conseil!.options
        .firstWhere((o) => o.id == choice)
        .fraudulent;
  }
}
