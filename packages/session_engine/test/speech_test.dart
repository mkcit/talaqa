import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:session_engine/session_engine.dart';
import 'package:test/test.dart';

void main() {
  final unit = Unit.fromJson(
      jsonDecode(File('../../assets/content/a2_1/unit_01.json').readAsStringSync()) as Map<String, dynamic>);

  test('أسطر الحوار بمتكلميها، وبترتيب جمل المحاكاة نفسه', () {
    const t = 'Sami: Good morning! My name is Sami.\nLina: Oh, hello!\nThe end.';
    expect(dialogueLines(t), const [
      SpokenLine('Good morning!', speaker: 'Sami'),
      SpokenLine('My name is Sami.', speaker: 'Sami'),
      SpokenLine('Oh, hello!', speaker: 'Lina'),
      SpokenLine('The end.'),
    ]);
    expect(dialogueLines(t).map((l) => l.text), transcriptSegments(t));
    for (final x in unit.inputTexts) {
      expect(dialogueLines(x.transcript).map((l) => l.text), transcriptSegments(x.transcript));
    }
    expect(const SpokenLine('a', speaker: 'b').toString(), 'b: a');
    expect(const SpokenLine('a').hashCode, const SpokenLine('a').hashCode);
  });

  test('المفتاح يوحّد المسافات ويضيف المتكلم', () {
    expect(speechKey('  Nice  to\nmeet you. '), 'Nice to meet you.');
    expect(speechKey('Hi.', speaker: 'Lina'), 'Lina|Hi.');
  });

  test('فهرس الوحدة: كل ما يقرؤه التطبيق، بلا تكرار', () {
    final cat = speechCatalog(unit);
    final keys = cat.map((i) => i.key).toList();
    expect(keys.toSet().length, keys.length);
    final t1 = unit.inputTexts.first;
    expect(keys, contains(speechKey(fullTextOf(t1.transcript))));
    final full = cat.firstWhere((i) => i.kind == 'full_text');
    expect(full.lines.length, greaterThan(5));
    expect(full.lines.first.speaker, 'Sami');
    for (final c in unit.chunks) {
      expect(keys, contains(speechKey(c.textEn)));
    }
    final prompt = cat.firstWhere((i) => i.kind == 'prompt');
    expect(prompt.lines.single.speaker, 'Teacher');
    expect(prompt.toJson()['lines'], [
      {'text': prompt.lines.single.text, 'speaker': 'Teacher'},
    ]);
  });
}
