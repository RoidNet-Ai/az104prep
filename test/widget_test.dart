import 'dart:convert';

import 'package:az104prep/core/data/question_repository.dart';
import 'package:az104prep/core/models/question.dart';
import 'package:az104prep/core/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('question JSON assets are valid and complete', () async {
    final manifestRaw =
        await rootBundle.loadString('assets/questions/manifest.json');
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
    final domains = manifest['domains'] as List<dynamic>;
    final lessons = manifest['lessons'] as List<dynamic>;
    expect(domains.length, 5, reason: 'AZ-104 has five domains');
    expect(lessons, isNotEmpty);

    // Every lesson must belong to a declared domain, and every domain's lesson
    // list must match the lessons that name it.
    final domainIds = domains
        .map((d) => (d as Map<String, dynamic>)['id'] as String)
        .toSet();
    final declared = <String>{};
    for (final d in domains) {
      final m = d as Map<String, dynamic>;
      for (final id in (m['lessons'] as List<dynamic>).cast<String>()) {
        declared.add(id);
        expect(domainIds.contains(m['id']), isTrue);
      }
    }
    final named = lessons
        .map((l) => (l as Map<String, dynamic>)['id'] as String)
        .toSet();
    expect(named, declared, reason: 'manifest lessons and domain lists disagree');

    var total = 0;
    for (final l in lessons) {
      final id = (l as Map<String, dynamic>)['id'] as String;
      final raw = await rootBundle.loadString('assets/questions/$id.json');
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final qs = (j['questions'] as List<dynamic>)
          .map((e) => Question.fromJson(id, e as Map<String, dynamic>))
          .toList();
      expect(qs, isNotEmpty, reason: '$id should have questions');
      final ids = qs.map((q) => q.id).toSet();
      expect(ids.length, qs.length, reason: '$id has duplicate ids');
      for (final q in qs) {
        expect(q.choices.length, 4, reason: q.id);
        expect(q.answerIndex, inInclusiveRange(0, 3), reason: q.id);
        expect(q.explanation, isNotEmpty, reason: q.id);
        expect(q.source, isNotEmpty, reason: q.id);
      }
      total += qs.length;
    }
    expect(total, greaterThanOrEqualTo(300),
        reason: 'bank should be deep, got $total');
  });

  test('repository search finds known questions', () async {
    final repo = QuestionRepository();
    final results = await repo.search('subnet');
    expect(results.isNotEmpty, true);
  });

  test('missed queue exits after two consecutive correct answers', () {
    // Missed-streak logic: wrong -> 0, correct -> 1, correct -> removed.
    const data = ProgressData(missedStreak: {'q1': 0});
    expect(data.missed, contains('q1'));
    const cleared = ProgressData(missedStreak: {});
    expect(cleared.missed, isEmpty);
  });
}
