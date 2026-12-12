import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:test/test.dart';

// الملفات الحقيقية التي يحمّلها التطبيق.
Map<String, dynamic> _read(String path) =>
    jsonDecode(File('../../$path').readAsStringSync()) as Map<String, dynamic>;
Map<String, dynamic> unitJson() => _read('assets/content/a2_1/unit_01.json');
Map<String, dynamic> stageJson() => _read('assets/content/a2_1/stage.json');
final rules = ContentRules.fromJson(_read('assets/config/content.rules.json'));

void main() {
  group('الوحدة النموذجية A2.1 / التعارف', () {
    test('تمر من الفحص بلا أخطاء ولا تحذيرات', () {
      final r = validateUnit(unitJson(), rules);
      expect(r.errors, isEmpty);
      expect(r.warnings, isEmpty);
      expect(r.isValid, isTrue);
    });

    test('تتحول إلى نموذج كامل', () {
      final u = Unit.fromJson(unitJson());
      expect(u.topicAr, 'التعارف');
      expect(u.chunks.length, 30);
      expect(u.patterns.length, 2);
      expect(u.inputTexts.length, 2);
      expect(u.scenarios.length, 3);
      expect(u.lessons.length, 6);
      expect(u.lessons.every((l) => l.totalMinutes == rules.lessonMinutes), isTrue);
      expect(u.lessons[4].steps[1].type, StepType.fluency432);
      expect(u.lessons[4].steps[1].prompt, isNotNull);
      expect(u.lessons[0].steps[2].refs.length, 5);
      expect(u.lessons[0].steps[4].prompts, isNotEmpty);
      expect(u.finalTask.rubric.criteria.first.levels.keys, [1, 2, 3, 4]);
      expect(u.chunk('a2_1.u01.c03')!.textEn, 'My name is ...');
      expect(u.chunk('missing'), isNull);
      expect(u.chunks.first.image, isNull);
      expect(u.patterns.first.examples, isNotEmpty);
      expect(u.scenarios.first.maxTurns, 10);
      expect(u.inputTexts.first.wordList, contains('neighbours'));
    });

    test('كل العبارات الثلاثين تظهر في أحد النصين الصوتيين', () {
      final u = Unit.fromJson(unitJson());
      final transcripts = u.inputTexts.map((t) => t.transcript).join('\n');
      for (final c in u.chunks) {
        expect(textContainsChunk(transcripts, c.textEn), isTrue, reason: c.textEn);
      }
    });
  });

  group('المرحلة A2.1', () {
    test('تمر من الفحص، والوحدات السبع غير المكتوبة تحذيرات لا أخطاء', () {
      final r = validateStage(stageJson(), rules);
      expect(r.errors, isEmpty);
      expect(r.warnings.length, 7);
    });

    test('تتحول إلى نموذج', () {
      final s = Stage.fromJson(stageJson());
      expect(s.code, 'A2.1');
      expect(s.levelMin, 2.0);
      expect(s.levelMax, 2.5);
      expect(s.units.where((u) => u.isWritten).length, 1);
      expect(s.canDos.length, 12);
      expect(s.canDos.first.linkedTaskIds, contains('a2_1.gate'));
      expect(s.gateTask.type, 'gate');
    });
  });

  group('المدقّق يلتقط الأخطاء', () {
    List<String> unitErrors(void Function(Map<String, dynamic> u) mutate) {
      final u = unitJson();
      mutate(u);
      return validateUnit(u, rules).errors;
    }

    Map<String, dynamic> at(Map<String, dynamic> u, String list, int i) =>
        (u[list] as List)[i] as Map<String, dynamic>;
    Map<String, dynamic> step(Map<String, dynamic> u, int lesson, int i) =>
        (at(u, 'lessons', lesson)['steps'] as List)[i] as Map<String, dynamic>;

    test('إصدار مخطط خاطئ', () {
      expect(unitErrors((u) => u['schemaVersion'] = 2), isNotEmpty);
    });
    test('مجموع مدد الجلسة لا يساوي 40', () {
      expect(unitErrors((u) => step(u, 0, 0)['minutes'] = 9), contains(contains('مجموع المدد')));
    });
    test('عبارة مستهدفة غير موجودة في النص', () {
      final e = unitErrors((u) => (at(u, 'inputTexts', 0)['targetChunkIds'] as List).add('a2_1.u01.c13'));
      expect(e, contains(contains('غير موجودة في النص')));
    });
    test('مرجع عبارة غير موجود', () {
      expect(unitErrors((u) => (at(u, 'scenarios', 0)['targetChunkIds'] as List).add('x')),
          contains(contains('مرجع غير موجود')));
    });
    test('معنى ليس بالعربية', () {
      expect(unitErrors((u) => at(u, 'chunks', 0)['meaning_ar'] = 'nice'),
          contains(contains('بالعربية')));
    });
    test('عبارة إنجليزية بلا حروف لاتينية', () {
      expect(unitErrors((u) => at(u, 'chunks', 0)['text_en'] = 'سعيد'),
          contains(contains('بالإنجليزية')));
    });
    test('معرّف مكرر', () {
      expect(unitErrors((u) => at(u, 'chunks', 1)['id'] = 'a2_1.u01.c01'),
          contains(contains('مكرر')));
    });
    test('عدد عبارات أقل من 25', () {
      expect(unitErrors((u) => (u['chunks'] as List).removeRange(0, 10)),
          contains(contains('unit.chunks')));
    });
    test('وظيفة عبارة غير مسموحة', () {
      expect(unitErrors((u) => at(u, 'chunks', 0)['function'] = 'joke'),
          contains(contains('غير مسموحة')));
    });
    test('نوع خطوة غير معروف', () {
      expect(unitErrors((u) => step(u, 0, 6)['type'] = 'dance'),
          contains(contains('نوع خطوة غير معروف')));
    });
    test('خطوة الملاحظة بأربع عبارات لا خمس', () {
      expect(unitErrors((u) => (step(u, 0, 2)['refs'] as List).removeLast()),
          contains(contains('refs')));
    });
    test('مستوى بلوم لا يصعد', () {
      expect(unitErrors((u) => at(u, 'lessons', 2)['bloomLevel'] = 1),
          contains(contains('بلوم')));
    });
    test('ترتيب جلسة خاطئ', () {
      expect(unitErrors((u) => at(u, 'lessons', 1)['order'] = 5), contains(contains('الترتيب')));
    });
    test('مرجع سيناريو ومهمة ونص خاطئ', () {
      final e = unitErrors((u) {
        step(u, 0, 5)['ref'] = 'nope';
        step(u, 5, 5)['ref'] = 'nope';
        step(u, 0, 1)['ref'] = 'nope';
      });
      expect(e.where((x) => x.contains('مرجع غير موجود')).length, 3);
    });
    test('خطوة 4/3/2 بلا موضوع، وإنتاج موجّه بلا أسئلة', () {
      final e = unitErrors((u) {
        step(u, 4, 1).remove('prompt');
        step(u, 0, 4)['prompts'] = [];
      });
      expect(e, contains(contains('prompt')));
      expect(e, contains(contains('قائمة فارغة')));
    });
    test('معيار تقييم ينقصه وصف درجة', () {
      expect(
          unitErrors((u) =>
              (((u['finalTask'] as Map)['rubric'] as Map)['criteria'] as List)[0]['levels']
                  .remove('4')),
          contains(contains('levels.4')));
    });
    test('مهمة بنوع خاطئ وبلا معايير', () {
      final e = unitErrors((u) {
        (u['finalTask'] as Map<String, dynamic>)['type'] = 'gate';
        ((u['finalTask'] as Map)['rubric'] as Map)['criteria'] = [];
      });
      expect(e, contains(contains('النوع')));
      expect(e, contains(contains('معيار واحد')));
    });
    test('أجزاء ليست كائنات أو قوائم', () {
      final e = unitErrors((u) {
        u['patterns'] = 'x';
        (u['chunks'] as List)[0] = 5;
        u['finalTask'] = null;
        at(u, 'lessons', 0)['steps'] = [7];
        u['order'] = 0;
      });
      expect(e, contains(contains('قائمة')));
      expect(e, contains(contains('كائناً')));
      expect(e, contains(contains('عدد صحيح موجب')));
    });
    test('عناصر فارغة في القوائم والأنواع الخاطئة', () {
      final e = unitErrors((u) {
        (u['inputTexts'] as List)[0] = 'x';
        (u['scenarios'] as List)[0] = 'x';
        (u['lessons'] as List)[0] = 'x';
        ((u['finalTask'] as Map)['rubric'] as Map)['criteria'] = ['x', {'name_ar': 'معيار', 'levels': 3}];
        u['goals_ar'] = ['', 3];
      });
      expect(e.length, greaterThanOrEqualTo(6));
    });
    test('مهمة بلا معيار تقييم', () {
      expect(unitErrors((u) => (u['finalTask'] as Map).remove('rubric')),
          contains(contains('rubric')));
    });

    List<String> stageErrors(void Function(Map<String, dynamic> s) mutate) {
      final s = stageJson();
      mutate(s);
      return validateStage(s, rules).errors;
    }

    test('مرحلة: رمز غير معروف ومستويات مقلوبة', () {
      final e = stageErrors((s) {
        s['code'] = 'Z9';
        s['levelMin'] = 3.0;
      });
      expect(e, contains(contains('code')));
      expect(e, contains(contains('levelMin')));
    });
    test('مرحلة: واصف لا يبدأ بأستطيع، وواصفات أقل من 12', () {
      final e = stageErrors((s) {
        ((s['canDos'] as List)[0] as Map)['text_ar'] = 'أعرّف بنفسي';
        (s['canDos'] as List).removeRange(5, 12);
      });
      expect(e, contains(contains('أستطيع')));
      expect(e, contains(contains('stage.canDos')));
    });
    test('مرحلة: ترتيب وحدة خاطئ، وعناصر ليست كائنات، وبلا بوابة', () {
      final e = stageErrors((s) {
        ((s['units'] as List)[1] as Map)['order'] = 9;
        (s['units'] as List)[2] = 'x';
        (s['canDos'] as List)[0] = 'x';
        s['gateTask'] = null;
      });
      expect(e, contains(contains('الترتيب')));
      expect(e, contains(contains('gateTask')));
    });
  });

  group('قواعد المحتوى', () {
    test('ملف قواعد ناقص يُرفض', () {
      final j = _read('assets/config/content.rules.json');
      expect(() => ContentRules.fromJson({...j}..remove('lessonMinutes')), throwsFormatException);
      expect(() => ContentRules.fromJson({...j, 'chunksPerUnit': 30}), throwsFormatException);
      expect(() => ContentRules.fromJson({...j, 'stageCodes': [1]}), throwsFormatException);
    });
  });

  group('مطابقة النص', () {
    test('العبارة ذات الفراغ تُطابق بجزئها الثابت', () {
      expect(chunkCore('My name is ...'), 'my name is');
      expect(chunkCore('Let me think…'), 'let me think');
      expect(textContainsChunk('Hi! My name is Sami.', 'My name is ...'), isTrue);
    });
    test('المطابقة بكلمات كاملة لا بأجزاء كلمات', () {
      expect(textContainsChunk('I live in Gaza.', 'I live in ...'), isTrue);
      expect(textContainsChunk('I lived in Gaza.', 'I live in ...'), isFalse);
      expect(textContainsChunk('anything', '...'), isFalse);
    });
    test('الفاصلة العلوية المائلة تُوحَّد', () {
      expect(textContainsChunk('I’m from Gaza', "I'm from ..."), isTrue);
    });
    test('wordSet لنص فارغ', () {
      expect(wordSet('  ...  '), isEmpty);
    });
    test('StepType.tryParse', () {
      expect(StepType.tryParse('noticing'), StepType.noticing);
      expect(StepType.tryParse('x'), isNull);
    });
  });
}
