import 'package:flutter_test/flutter_test.dart';

import 'package:la_permanence/game/case_session.dart';
import 'package:la_permanence/models/models.dart';

CaseFile _caseWithTwoIrregularities() => CaseFile.fromJson({
      'id': 'test',
      'chapter': 1,
      'order': 1,
      'title': 'Cas de test',
      'difficulty': 'Facile',
      'characterId': 'lea',
      'recit': 'Récit.',
      'actionPoints': 2,
      'questions': [
        {'id': 'q1', 'text': 'Q1', 'isKey': true, 'answer': 'R1', 'revealsFactId': 'f1'},
        {'id': 'q2', 'text': 'Q2', 'isKey': false, 'answer': 'R2', 'revealsFactId': 'f2'},
        {'id': 'q3', 'text': 'Q3', 'isKey': true, 'answer': 'R3', 'revealsFactId': 'f3'},
      ],
      'facts': [
        {'id': 'f1', 'text': 'F1', 'illegal': true, 'irregularityId': 'irr1', 'explanation': 'E1'},
        {'id': 'f2', 'text': 'F2', 'illegal': false, 'trapExplanation': 'Piège'},
        {'id': 'f3', 'text': 'F3', 'illegal': true, 'irregularityId': 'irr2', 'explanation': 'E3'},
      ],
      'irregularities': [
        {
          'id': 'irr1',
          'label': 'Irrégularité 1',
          'foundations': [
            {'text': 'Bon', 'article': 'Art. 1', 'correct': true},
            {'text': 'Faux', 'article': 'Art. 2', 'correct': false, 'whyWrong': 'Non'},
            {'text': 'Faux', 'article': 'Art. 3', 'correct': false, 'whyWrong': 'Non'},
          ],
        },
        {
          'id': 'irr2',
          'label': 'Irrégularité 2',
          'foundations': [
            {'text': 'Faux', 'article': 'Art. 4', 'correct': false, 'whyWrong': 'Non'},
            {'text': 'Bon', 'article': 'Art. 5', 'correct': true},
            {'text': 'Faux', 'article': 'Art. 6', 'correct': false, 'whyWrong': 'Non'},
          ],
        },
      ],
      'sanctions': [
        {
          'id': 's1',
          'plan': 'Amende',
          'question': 'Combien ?',
          'options': ['1', '2', '3'],
          'correctIndex': 1,
          'explanation': 'Parce que.',
        },
      ],
      'conseil': null,
      'verdict': {
        'outcome': 'illegal',
        'stampText': 'ILLÉGAL',
        'realCase': 'Affaire.',
        'jurisprudence': 'Jurisprudence.',
      },
      'fiches': ['fiche_test'],
      'sources': [
        {'ref': 'Réf.', 'url': 'https://example.org', 'verifiedOn': '2026-07-14'},
      ],
    });

void main() {
  test('Parcours parfait : score maximal, 3 étoiles', () {
    final caseFile = _caseWithTwoIrregularities();
    final session = CaseSession(caseFile);

    // Phase 2 : les deux questions clés (2 PA).
    session.ask(caseFile.questions[0]);
    session.ask(caseFile.questions[2]);
    expect(session.paLeft, 0);
    expect(session.questionsScore, 2);

    // Phase 3 : retenir les deux faits illégaux révélés.
    session.toggleFact('f1');
    session.toggleFact('f3');
    session.validateAnalysis();
    expect(session.factsScore, 2);
    expect(session.spottedIrregularities.length, 2);

    // Phase 4 : bons fondements.
    session.chooseFoundation(caseFile.irregularities[0], 0);
    session.chooseFoundation(caseFile.irregularities[1], 1);
    expect(session.foundationsScore, 4);

    // Phase 5 : bonne sanction.
    session.chooseSanction(caseFile.sanctions[0], 1);
    expect(session.sanctionsScore, 1);

    expect(session.score, session.maxScore);
    expect(session.stars, 3);
    expect(session.perfect, isTrue);
    expect(session.allSanctionsCorrect, isTrue);
  });

  test('Faux positif : un fait légal sélectionné pénalise le score', () {
    final caseFile = _caseWithTwoIrregularities();
    final session = CaseSession(caseFile);

    session.ask(caseFile.questions[0]);
    session.ask(caseFile.questions[1]); // fausse piste
    session.toggleFact('f1');
    session.toggleFact('f2'); // faux positif
    session.validateAnalysis();

    expect(session.factsScore, 0); // 1 bon − 1 faux positif
    expect(session.spottedIrregularities.length, 1);
    expect(session.stars, lessThan(3));
  });

  test('Sans irrégularité repérée, la phase Fondement est sautée', () {
    final caseFile = _caseWithTwoIrregularities();
    final session = CaseSession(caseFile);
    session.goTo(Phase.analyse);
    session.validateAnalysis();
    expect(session.spottedIrregularities, isEmpty);
    expect(session.nextPhase, Phase.sanction);
  });
}
