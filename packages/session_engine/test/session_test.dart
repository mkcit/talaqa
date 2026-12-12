import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:session_engine/session_engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> _read(String path) =>
    jsonDecode(File('../../$path').readAsStringSync()) as Map<String, dynamic>;

final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final stage = Stage.fromJson(_read('assets/content/a2_1/stage.json'));
final config = SessionConfig.fromJson(_read('assets/config/session.config.json'));
final partnerTemplate = File('../../assets/prompts/partner.txt').readAsStringSync();

void main() {
  group('إعدادات الجلسة', () {
    test('الملف الحقيقي صالح', () {
      expect(config.minimumSteps.map((s) => s.type), [StepType.srsWarmup, StepType.shadowing]);
      expect(config.minimumSteps.fold(0, (a, s) => a + s.minutes), 10);
      expect(config.checkpointSeconds, 5);
      expect(config.partnerMaxWordsFor('A2.1'), 20);
      expect(config.partnerMaxWordsFor('B1.2'), 35);
      expect(config.partnerMaxWordsFor('B2.2'), 50);
    });
    test('مستوى بلا طول رد مسجّل خطأ', () {
      expect(() => config.partnerMaxWordsFor('C1'), throwsArgumentError);
    });
    test('ملف ناقص أو خاطئ يُرفض', () {
      final j = _read('assets/config/session.config.json');
      expect(() => SessionConfig.fromJson({...j}..remove('checkpointSeconds')), throwsFormatException);
      expect(
          () => SessionConfig.fromJson({
                ...j,
                'minimumSession': {
                  'steps': [
                    {'type': 'dance', 'minutes': 5}
                  ]
                }
              }),
          throwsFormatException);
      expect(() => SessionConfig.fromJson({...j, 'partnerMaxWords': {'A2': 'x'}}), throwsFormatException);
      expect(() => SessionConfig.fromJson({...j, 'minimumSession': 3}), throwsFormatException);
    });
  });

  group('خطة الجلسة', () {
    test('الجلسة الكاملة هي خطوات الدرس كما هي', () {
      final plan = planSession(unit: unit, lesson: unit.lessons[0], mode: SessionMode.full, config: config);
      expect(plan.steps.length, 7);
      expect(plan.totalMinutes, 40);
      expect(plan.steps[1].type, StepType.comprehensibleInput);
      expect(plan.steps[1].ref, 'a2_1.u01.t1');
      expect(plan.lessonId, 'a2_1.u01.l1');
      expect(plan.unitId, 'a2_1.u01');
    });
    test('جلسة الحد الأدنى: مراجعة 5 دقائق + محاكاة الدرس 5 دقائق', () {
      final plan = planSession(unit: unit, lesson: unit.lessons[2], mode: SessionMode.minimum, config: config);
      expect(plan.steps.map((s) => s.type), [StepType.srsWarmup, StepType.shadowing]);
      expect(plan.totalMinutes, 10);
      expect(plan.steps[1].ref, 'a2_1.u01.t2', reason: 'نص المحاكاة من الدرس نفسه');
    });
    test('درس بلا خطوة محاكاة يأخذ أول نص في الوحدة', () {
      final lesson = Lesson(id: 'x', order: 1, bloomLevel: 1, titleAr: 'تجربة', steps: const [
        LessonStep(type: StepType.reflection, minutes: 2),
      ]);
      final plan = planSession(unit: unit, lesson: lesson, mode: SessionMode.minimum, config: config);
      expect(plan.steps[1].ref, unit.inputTexts.first.id);
    });
    test('SessionMode.fromKey', () {
      expect(SessionMode.fromKey('minimum'), SessionMode.minimum);
      expect(() => SessionMode.fromKey('x'), throwsArgumentError);
    });
  });

  group('التنقل بين الخطوات', () {
    final plan = planSession(unit: unit, lesson: unit.lessons[0], mode: SessionMode.full, config: config);

    test('البداية والوقت والانتقال', () {
      var c = SessionCursor.start();
      expect(c.stepIndex, 0);
      c = c.tick(3).tick(2);
      expect(c.stepElapsedSec, 5);
      expect(c.remainingSec(plan), 7 * 60 - 5);
      c = c.next(plan);
      expect(c.stepIndex, 1);
      expect(c.stepElapsedSec, 0);
      expect(c.totalElapsedSec, 5);
      expect(c.isComplete, isFalse);
    });
    test('تجاوز الوقت المقترح يعطي وقتاً متبقياً سالباً', () {
      final c = SessionCursor.start().tick(7 * 60 + 12);
      expect(c.remainingSec(plan), -12);
      expect(c.isOvertime(plan), isTrue);
    });
    test('آخر خطوة ثم الإنهاء', () {
      var c = SessionCursor.start();
      for (var i = 0; i < 6; i++) {
        c = c.tick(10).next(plan);
      }
      expect(c.isLastStep(plan), isTrue);
      c = c.tick(10).next(plan);
      expect(c.isComplete, isTrue);
      expect(c.totalElapsedSec, 70);
      expect(() => c.next(plan), throwsStateError);
    });
    test('وقت سالب خطأ، والاستئناف يحفظ القيم', () {
      expect(() => SessionCursor.start().tick(-1), throwsArgumentError);
      const c = SessionCursor(stepIndex: 3, stepElapsedSec: 40, totalElapsedSec: 900);
      expect(c.stepIndex, 3);
      expect(c.isComplete, isFalse);
    });
  });

  group('الدرس التالي', () {
    final units = {unit.id: unit};
    test('أول درس لم يكتمل', () {
      final n = nextLesson(stage: stage, units: units, completedLessonIds: {});
      expect(n!.lesson.id, 'a2_1.u01.l1');
      expect(n.unit.id, 'a2_1.u01');
      final n3 = nextLesson(
          stage: stage, units: units, completedLessonIds: {'a2_1.u01.l1', 'a2_1.u01.l2', 'junk'});
      expect(n3!.lesson.id, 'a2_1.u01.l3');
      expect(n3.lessonNumber, 3);
      expect(n3.lessonCount, 6);
    });
    test('بعد آخر درس مكتوب لا يوجد التالي', () {
      final all = {for (final l in unit.lessons) l.id};
      expect(nextLesson(stage: stage, units: units, completedLessonIds: all), isNull);
    });
    test('وحدة مكتوبة في المرحلة لكنها لم تُحمَّل تُتجاوز', () {
      expect(nextLesson(stage: stage, units: const {}, completedLessonIds: {}), isNull);
    });
  });

  group('نص شريك المحادثة', () {
    test('يملأ كل القيم من السيناريو والمستوى', () {
      final s = unit.scenarios.first;
      final text = partnerPrompt(
          template: partnerTemplate, scenario: s, unit: unit, stageCode: 'A2.1', config: config);
      expect(text, contains(s.persona));
      expect(text, contains(s.settingAr));
      expect(text, contains('مستوى محاورك: A2.1'));
      expect(text, contains('لا يتجاوز 20 كلمة'));
      expect(text, contains('Nice to meet you. · My name is ...'));
      expect(text, contains('بعد 10 دوراً'));
      expect(text, isNot(contains('{')));
    });
    test('قالب فيه مكان غير معروف أو قيمة ناقصة خطأ', () {
      expect(() => fillTemplate('Hi {name} {age}', {'name': 'x'}), throwsArgumentError);
      expect(fillTemplate('Hi {name}', {'name': 'Sami'}), 'Hi Sami');
    });
  });

  group('مقاطع المحاكاة والإبراز', () {
    test('النص يُقسم إلى جمل بلا أسماء المتكلمين', () {
      final segs = transcriptSegments(unit.inputTexts.first.transcript);
      expect(segs.first, 'Good morning!');
      expect(segs[1], 'Let me introduce myself.');
      expect(segs, contains("I'm from Nablus, but I live in Gaza now."));
      expect(segs.any((s) => s.contains('Sami:')), isFalse);
    });
    test('سطر بلا متكلم ونص فارغ', () {
      expect(transcriptSegments('Hello there. How are you?'), ['Hello there.', 'How are you?']);
      expect(transcriptSegments('  \n '), isEmpty);
    });
    test('إبراز العبارات المستهدفة في النص', () {
      const text = 'Teacher: Thank you. What do you like doing? In my free time, I play.';
      final r = highlightRanges(text, ['What do you like doing?', 'In my free time, I ...', 'Me too.']);
      expect(r.length, 2);
      expect(text.substring(r[0].start, r[0].end), 'What do you like doing');
      expect(text.substring(r[1].start, r[1].end), 'In my free time, I');
    });
    test('لا إبراز داخل كلمة، والتداخل يُدمج، والمطابقة لا تعتمد على حالة الأحرف', () {
      expect(highlightRanges('Ahi there', ['Hi']), isEmpty);
      final r = highlightRanges('nice to meet you too', ['Nice to meet you.', 'Nice to meet you too.']);
      expect(r.length, 1);
      expect(r.single.end, 20);
      expect(highlightRanges('abc', ['...']), isEmpty);
    });
    test('عرض الوقت', () {
      expect(formatClock(372), '06:12');
      expect(formatClock(0), '00:00');
      expect(formatClock(-12), '+00:12');
      expect(formatClock(3725), '62:05');
    });
  });
}
