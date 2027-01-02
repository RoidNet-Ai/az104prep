// Guards the source record on every question.
//
// Each question must name the page that states its fact, the passage from that
// page, and the date the page was read. A question without that record is an
// unverified claim, which is what the bank had before this pass.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every question carries a page, a passage and a date', () {
    final manifest = jsonDecode(
      File('assets/questions/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final lessons = (manifest['lessons'] as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['id'] as String)
        .toList();

    var checked = 0;
    for (final id in lessons) {
      final file = File('assets/questions/$id.json');
      expect(file.existsSync(), true, reason: '$id has no question file');
      final bank = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final questions = (bank['questions'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      for (final q in questions) {
        final qid = q['id'] as String;
        final verified = q['verified'];
        expect(verified, isA<Map<String, dynamic>>(),
            reason: '$qid has no verified record');
        final v = verified as Map<String, dynamic>;
        final page = v['page'] as String? ?? '';
        final quote = v['quote'] as String? ?? '';
        final on = v['on'] as String? ?? '';
        expect(page.startsWith('https://'), true,
            reason: '$qid: page must be an https URL');
        expect(quote.length, greaterThanOrEqualTo(40),
            reason: '$qid: the passage is too short to state a fact');
        expect(on.isNotEmpty, true, reason: '$qid: no read date');
        expect((q['source'] as String).contains(page), true,
            reason: '$qid: the citation line does not carry the page');
        checked++;
      }
    }
    expect(checked, greaterThanOrEqualTo(300),
        reason: 'the bank should stay deep, checked $checked');
  });
}
