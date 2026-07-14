import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/models.dart';

/// Charge le contenu éditorial (cas, personnages, fiches) depuis les JSON
/// versionnés. À terme, ce contenu sera servi par API pour pousser des
/// correctifs juridiques sans mise à jour de l'app (PRD §10-11).
class ContentService {
  static const chapterNames = {
    1: 'Salaire et temps de travail',
    2: 'Contrats et ruptures',
    3: 'Discriminations et harcèlement',
  };

  static const _caseIds = ['a1', 'a2', 'a3', 'a4', 'a5'];

  final Map<String, Character> characters = {};
  final Map<String, Fiche> fiches = {};
  final List<CaseFile> cases = [];

  Future<void> load() async {
    final charsJson = jsonDecode(
        await rootBundle.loadString('assets/content/characters.json'))
        as Map<String, dynamic>;
    for (final c in (charsJson['characters'] as List)) {
      final character = Character.fromJson(c as Map<String, dynamic>);
      characters[character.id] = character;
    }

    final fichesJson =
        jsonDecode(await rootBundle.loadString('assets/content/fiches.json'))
            as Map<String, dynamic>;
    for (final f in (fichesJson['fiches'] as List)) {
      final fiche = Fiche.fromJson(f as Map<String, dynamic>);
      fiches[fiche.id] = fiche;
    }

    for (final id in _caseIds) {
      final j = jsonDecode(
              await rootBundle.loadString('assets/content/cases/$id.json'))
          as Map<String, dynamic>;
      cases.add(CaseFile.fromJson(j));
    }
    cases.sort((a, b) => a.order.compareTo(b.order));
  }

  Character characterOf(CaseFile c) => characters[c.characterId]!;

  CaseFile caseById(String id) => cases.firstWhere((c) => c.id == id);

  List<CaseFile> casesOfChapter(int chapter) =>
      cases.where((c) => c.chapter == chapter).toList();

  List<Fiche> fichesOfCase(CaseFile c) =>
      c.ficheIds.map((id) => fiches[id]!).toList();

  List<String> get themes =>
      fiches.values.map((f) => f.theme).toSet().toList()..sort();
}
