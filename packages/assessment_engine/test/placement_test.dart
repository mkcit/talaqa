import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

void main() {
  final json = jsonDecode(File('../../assets/config/placement.json').readAsStringSync()) as Map<String, dynamic>;
  final cfg = PlacementConfig.fromJson(json);

  Set<String> knowBands(int n, {int pseudo = 0}) => {
        for (final b in cfg.bands.take(n)) ...b,
        ...cfg.pseudowords.take(pseudo),
      };

  test('الملف: خمس شرائح من 8، و10 مخترعة، و3 مهام، ومراحل مرتبة', () {
    expect(cfg.bands, hasLength(5));
    expect(cfg.bands.every((b) => b.length == 8), isTrue);
    expect(cfg.pseudowords, hasLength(10));
    expect(cfg.items, hasLength(50));
    expect(cfg.items.toSet(), hasLength(50), reason: 'لا تكرار');
    expect(cfg.speakingTasks.map((t) => t.id), ['intro', 'describe', 'opinion']);
    expect(cfg.stageByVocab.first.min, 0);
  });

  test('ترتيب البنود ممزوج وثابت', () {
    expect(cfg.items, isNot(equals([...cfg.bands.expand((b) => b), ...cfg.pseudowords])));
    expect(PlacementConfig.fromJson(json).items, cfg.items);
  });

  test('بلا تخمين: كل شريحة معروفة كاملة تضيف ألفاً', () {
    final r = scoreVocabulary(knowBands(2), cfg);
    expect(r.estimate, 2000);
    expect(r.falseAlarmRate, 0);
    expect(r.reliable, isTrue);
    expect(r.stage, 'A2.2');
    expect(scoreVocabulary(const {}, cfg).stage, 'A1');
    expect(scoreVocabulary(knowBands(5), cfg).stage, 'B2.2');
  });

  test('التخمين يُخصم، وكثرته تجعل النتيجة غير موثوقة', () {
    // شريحتان كاملتان ونصف الثالثة، مع كلمة مخترعة واحدة من عشر
    final known = {...knowBands(2), ...cfg.bands[2].take(4), cfg.pseudowords.first};
    final r = scoreVocabulary(known, cfg);
    const f = 0.1;
    expect(r.falseAlarmRate, f);
    expect(r.estimate, closeTo(1000 * 2 * (1 - f) / (1 - f) + 1000 * (0.5 - f) / (1 - f), 1e-6));
    expect(r.reliable, isTrue);

    final guesser = scoreVocabulary(knowBands(5, pseudo: 5), cfg);
    expect(guesser.reliable, isFalse);
    expect(guesser.estimate, closeTo(5000, 1e-6), reason: 'من يعرف كل الشرائح يبقى عنده التقدير الكامل');
    final all = scoreVocabulary(knowBands(5, pseudo: 10), cfg);
    expect(all.estimate, 0, reason: 'من قال «أعرف» لكل شيء لا نعرف عنه شيئاً');
    expect(all.reliable, isFalse);
  });

  test('ملف ناقص يُرفض', () {
    expect(() => PlacementConfig.fromJson({...json}..remove('bands')), throwsFormatException);
    expect(() => PlacementConfig.fromJson({...json, 'stageByVocab': []}), throwsFormatException);
  });
}
