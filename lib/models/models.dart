import 'package:flutter/material.dart';

/// Modèles du gabarit de cas (PRD §8.2) et du Mémo du droit (PRD §5.2).

class Character {
  final String id;
  final String name;
  final int age;
  final String job;
  final Color color;
  final String bio;

  const Character({
    required this.id,
    required this.name,
    required this.age,
    required this.job,
    required this.color,
    required this.bio,
  });

  factory Character.fromJson(Map<String, dynamic> j) => Character(
        id: j['id'] as String,
        name: j['name'] as String,
        age: j['age'] as int,
        job: j['job'] as String,
        color: Color(int.parse(j['color'] as String)),
        bio: j['bio'] as String,
      );
}

class CaseQuestion {
  final String id;
  final String text;
  final bool isKey;
  final String answer;
  final String revealsFactId;

  const CaseQuestion({
    required this.id,
    required this.text,
    required this.isKey,
    required this.answer,
    required this.revealsFactId,
  });

  factory CaseQuestion.fromJson(Map<String, dynamic> j) => CaseQuestion(
        id: j['id'] as String,
        text: j['text'] as String,
        isKey: j['isKey'] as bool,
        answer: j['answer'] as String,
        revealsFactId: j['revealsFactId'] as String,
      );
}

class CaseFact {
  final String id;
  final String text;
  final bool illegal;
  final String? irregularityId;
  final String? explanation;
  final String? trapExplanation;

  const CaseFact({
    required this.id,
    required this.text,
    required this.illegal,
    this.irregularityId,
    this.explanation,
    this.trapExplanation,
  });

  factory CaseFact.fromJson(Map<String, dynamic> j) => CaseFact(
        id: j['id'] as String,
        text: j['text'] as String,
        illegal: j['illegal'] as bool,
        irregularityId: j['irregularityId'] as String?,
        explanation: j['explanation'] as String?,
        trapExplanation: j['trapExplanation'] as String?,
      );

  /// Pourquoi ce fait est (il)légal — affiché au débrief de l'analyse.
  String get debrief => illegal ? (explanation ?? '') : (trapExplanation ?? '');
}

class Foundation {
  final String text;
  final String article;
  final bool correct;
  final String? whyWrong;

  const Foundation({
    required this.text,
    required this.article,
    required this.correct,
    this.whyWrong,
  });

  factory Foundation.fromJson(Map<String, dynamic> j) => Foundation(
        text: j['text'] as String,
        article: j['article'] as String,
        correct: j['correct'] as bool,
        whyWrong: j['whyWrong'] as String?,
      );
}

class Irregularity {
  final String id;
  final String label;
  final List<Foundation> foundations;

  const Irregularity({
    required this.id,
    required this.label,
    required this.foundations,
  });

  factory Irregularity.fromJson(Map<String, dynamic> j) => Irregularity(
        id: j['id'] as String,
        label: j['label'] as String,
        foundations: (j['foundations'] as List)
            .map((e) => Foundation.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SanctionQuestion {
  final String id;
  final String plan;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const SanctionQuestion({
    required this.id,
    required this.plan,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory SanctionQuestion.fromJson(Map<String, dynamic> j) => SanctionQuestion(
        id: j['id'] as String,
        plan: j['plan'] as String,
        question: j['question'] as String,
        options: (j['options'] as List).cast<String>(),
        correctIndex: j['correctIndex'] as int,
        explanation: j['explanation'] as String,
      );
}

class ConseilOption {
  final String id;
  final String text;
  final bool correct;
  final bool fraudulent;
  final String feedback;

  const ConseilOption({
    required this.id,
    required this.text,
    required this.correct,
    required this.fraudulent,
    required this.feedback,
  });

  factory ConseilOption.fromJson(Map<String, dynamic> j) => ConseilOption(
        id: j['id'] as String,
        text: j['text'] as String,
        correct: j['correct'] as bool,
        fraudulent: j['fraudulent'] as bool,
        feedback: j['feedback'] as String,
      );
}

class Conseil {
  final String intro;
  final String question;
  final List<ConseilOption> options;

  const Conseil({
    required this.intro,
    required this.question,
    required this.options,
  });

  factory Conseil.fromJson(Map<String, dynamic> j) => Conseil(
        intro: j['intro'] as String,
        question: j['question'] as String,
        options: (j['options'] as List)
            .map((e) => ConseilOption.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Verdict {
  final String outcome; // 'legal' | 'illegal'
  final String stampText;
  final String realCase;
  final String jurisprudence;
  final bool lucidityBadge;

  const Verdict({
    required this.outcome,
    required this.stampText,
    required this.realCase,
    required this.jurisprudence,
    this.lucidityBadge = false,
  });

  factory Verdict.fromJson(Map<String, dynamic> j) => Verdict(
        outcome: j['outcome'] as String,
        stampText: j['stampText'] as String,
        realCase: j['realCase'] as String,
        jurisprudence: j['jurisprudence'] as String,
        lucidityBadge: (j['lucidityBadge'] as bool?) ?? false,
      );
}

class SourceRef {
  final String ref;
  final String url;
  final String verifiedOn;
  final String? note;

  const SourceRef({
    required this.ref,
    required this.url,
    required this.verifiedOn,
    this.note,
  });

  factory SourceRef.fromJson(Map<String, dynamic> j) => SourceRef(
        ref: j['ref'] as String,
        url: j['url'] as String,
        verifiedOn: j['verifiedOn'] as String,
        note: j['note'] as String?,
      );
}

class CaseFile {
  final String id;
  final int chapter;
  final int order;
  final String title;
  final String difficulty;
  final String characterId;
  final String recit;
  final int actionPoints;
  final String? analysisHint;
  final List<CaseQuestion> questions;
  final List<CaseFact> facts;
  final List<Irregularity> irregularities;
  final List<SanctionQuestion> sanctions;
  final Conseil? conseil;
  final Verdict verdict;
  final List<String> ficheIds;
  final List<SourceRef> sources;

  const CaseFile({
    required this.id,
    required this.chapter,
    required this.order,
    required this.title,
    required this.difficulty,
    required this.characterId,
    required this.recit,
    required this.actionPoints,
    this.analysisHint,
    required this.questions,
    required this.facts,
    required this.irregularities,
    required this.sanctions,
    this.conseil,
    required this.verdict,
    required this.ficheIds,
    required this.sources,
  });

  factory CaseFile.fromJson(Map<String, dynamic> j) => CaseFile(
        id: j['id'] as String,
        chapter: j['chapter'] as int,
        order: j['order'] as int,
        title: j['title'] as String,
        difficulty: j['difficulty'] as String,
        characterId: j['characterId'] as String,
        recit: j['recit'] as String,
        actionPoints: j['actionPoints'] as int,
        analysisHint: j['analysisHint'] as String?,
        questions: (j['questions'] as List)
            .map((e) => CaseQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        facts: (j['facts'] as List)
            .map((e) => CaseFact.fromJson(e as Map<String, dynamic>))
            .toList(),
        irregularities: (j['irregularities'] as List)
            .map((e) => Irregularity.fromJson(e as Map<String, dynamic>))
            .toList(),
        sanctions: (j['sanctions'] as List)
            .map((e) => SanctionQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        conseil: j['conseil'] == null
            ? null
            : Conseil.fromJson(j['conseil'] as Map<String, dynamic>),
        verdict: Verdict.fromJson(j['verdict'] as Map<String, dynamic>),
        ficheIds: (j['fiches'] as List).cast<String>(),
        sources: (j['sources'] as List)
            .map((e) => SourceRef.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  CaseFact factById(String id) => facts.firstWhere((f) => f.id == id);

  int get keyQuestionCount => questions.where((q) => q.isKey).length;
}

class CostBlock {
  final String reparation;
  final String amende;
  final String penal;

  const CostBlock({
    required this.reparation,
    required this.amende,
    required this.penal,
  });

  factory CostBlock.fromJson(Map<String, dynamic> j) => CostBlock(
        reparation: j['reparation'] as String,
        amende: j['amende'] as String,
        penal: j['penal'] as String,
      );
}

class ReviewQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const ReviewQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory ReviewQuestion.fromJson(Map<String, dynamic> j) => ReviewQuestion(
        question: j['question'] as String,
        options: (j['options'] as List).cast<String>(),
        correctIndex: j['correctIndex'] as int,
        explanation: j['explanation'] as String,
      );
}

class Fiche {
  final String id;
  final String title;
  final String theme;
  final String caseId;
  final String article;
  final String summary;
  final CostBlock cost;
  final String legifranceUrl;
  final List<String> contacts;
  final String verifiedOn;
  final List<ReviewQuestion> reviewQuestions;

  const Fiche({
    required this.id,
    required this.title,
    required this.theme,
    required this.caseId,
    required this.article,
    required this.summary,
    required this.cost,
    required this.legifranceUrl,
    required this.contacts,
    required this.verifiedOn,
    required this.reviewQuestions,
  });

  factory Fiche.fromJson(Map<String, dynamic> j) => Fiche(
        id: j['id'] as String,
        title: j['title'] as String,
        theme: j['theme'] as String,
        caseId: j['caseId'] as String,
        article: j['article'] as String,
        summary: j['summary'] as String,
        cost: CostBlock.fromJson(j['cost'] as Map<String, dynamic>),
        legifranceUrl: j['legifranceUrl'] as String,
        contacts: (j['contacts'] as List).cast<String>(),
        verifiedOn: j['verifiedOn'] as String,
        reviewQuestions: (j['reviewQuestions'] as List)
            .map((e) => ReviewQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// Texte indexé par la recherche plein texte du Mémo (PRD §5.2).
  String get searchBlob => [
        title,
        theme,
        article,
        summary,
        cost.reparation,
        cost.amende,
        cost.penal,
        ...contacts,
      ].join(' ').toLowerCase();
}
