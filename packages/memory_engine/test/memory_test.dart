import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> _read(String path) =>
    jsonDecode(File('../../$path').readAsStringSync()) as Map<String, dynamic>;

final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final config = MemoryConfig.fromJson(_read('assets/config/memory.config.json'));
final now = DateTime.utc(2026, 12, 12, 9);
Chunk chunk(String n) => unit.chunk('a2_1.u01.c$n')!;

/// جدولة بلا عشوائية حتى تكون نتائج الاختبار ثابتة.
final scheduler = MemoryScheduler(config, fuzz: false);

void main() {
  group('الإعدادات', () {
    test('الملف الحقيقي صالح', () {
      expect(config.desiredRetention, 0.9);
      expect(config.newCardsPerDayFor('A2.1'), 10);
      expect(config.newCardsPerDayFor('B1.2'), 15);
      expect(config.newCardsPerDayFor('B2.1'), 20);
      expect(config.maxDueBeforeNoNew, 60);
      expect(config.matureIntervalDays, 21);
    });
    test('مستوى بلا حد يومي، وملف ناقص', () {
      expect(() => config.newCardsPerDayFor('C1'), throwsArgumentError);
      final j = _read('assets/config/memory.config.json');
      expect(() => MemoryConfig.fromJson({...j}..remove('desiredRetention')), throwsFormatException);
      expect(() => MemoryConfig.fromJson({...j, 'learningStepsMinutes': ['x']}), throwsFormatException);
      expect(() => MemoryConfig.fromJson({...j, 'newCardsPerDay': 3}), throwsFormatException);
      expect(() => MemoryConfig.fromJson({...j, 'desiredRetention': 1.5}), throwsFormatException);
    });
  });

  group('توليد البطاقات', () {
    test('عبارة لوحظت بجملة شخصية: بطاقة إنتاج وبطاقة إكمال من الجملة الشخصية', () {
      final cards = cardsForNoticedChunk(chunk('05'), unitId: unit.id, personalSentence: 'I live in Nuseirat with my kids.', now: now);
      expect(cards.map((c) => c.type), [CardType.produce, CardType.cloze]);
      final produce = cards[0];
      expect(produce.id, 'a2_1.u01.c05#produce');
      expect(produce.promptAr, 'أسكن في ...');
      expect(produce.answerEn, 'I live in ...');
      expect(produce.hintEn, '_____ Nuseirat with my kids.');
      expect(produce.isNew, isTrue);
      final cloze = cards[1];
      expect(cloze.promptEn, '_____ Nuseirat with my kids.');
      expect(cloze.answerEn, 'I live in Nuseirat with my kids.');
      expect(cloze.sourceType, CardSource.personal);
    });
    test('بلا جملة شخصية: الإكمال من مثال العبارة، والتلميح من المثال', () {
      final cards = cardsForNoticedChunk(chunk('03'), unitId: unit.id, personalSentence: null, now: now);
      expect(cards[1].promptEn, '_____ Mohammed.');
      expect(cards[1].sourceType, CardSource.chunk);
      expect(cards[0].hintEn, '_____ Mohammed.');
    });
    test('جملة شخصية لا تحوي العبارة: تبقى تلميحاً كما هي، والإكمال من المثال', () {
      final cards = cardsForNoticedChunk(chunk('03'), unitId: unit.id, personalSentence: 'Hi, I am Mo.', now: now);
      expect(cards[0].hintEn, 'Hi, I am Mo.');
      expect(cards[1].promptEn, '_____ Mohammed.');
    });
    test('عبارة لا يمكن إخفاؤها في أي جملة: بطاقة إنتاج وحدها', () {
      const c = Chunk(id: 'x', textEn: 'Bye', meaningAr: 'وداعاً', function: 'closing', cefr: 'A1', freqBand: 1, audio: 'a', image: null, examples: ['See you.']);
      final cards = cardsForNoticedChunk(c, unitId: 'u', personalSentence: null, now: now);
      expect(cards.single.type, CardType.produce);
      expect(cards.single.hintEn, isNull);
    });
    test('عبارة ضُغطت في النص: بطاقة تعرّف', () {
      final c = cardForTappedChunk(chunk('06'), unitId: unit.id, now: now);
      expect(c.type, CardType.recognize);
      expect(c.promptEn, 'Where are you from?');
      expect(c.answerAr, 'من أين أنت؟');
    });
    test('خطأ شخصي: بطاقة تصحيح', () {
      final c = cardForError(
        errorId: 'e1', unitId: unit.id, original: 'She work in a hospital.', correction: 'She works in a hospital.',
        explanationAr: 'مع she نضيف s.', now: now);
      expect(c.type, CardType.fix);
      expect(c.id, 'e1#fix');
      expect(c.answerAr, 'مع she نضيف s.');
    });
    test('البطاقة تُحفظ وتُستعاد كما هي', () {
      final c = cardsForNoticedChunk(chunk('05'), unitId: unit.id, personalSentence: 'I live in Gaza.', now: now).first;
      final back = StudyCard.fromJson(jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>);
      expect(back.id, c.id);
      expect(back.type, c.type);
      expect(back.hintEn, c.hintEn);
      expect(back.fsrsCard.due, c.fsrsCard.due);
      expect(back.isNew, isTrue);
    });
    test('أنواع غير معروفة تُرفض', () {
      expect(() => CardType.fromKey('x'), throwsArgumentError);
      expect(() => CardSource.fromKey('x'), throwsArgumentError);
    });
  });

  group('إخفاء العبارة في جملة', () {
    test('الجزء الثابت قبل الفراغ، دون حالة الأحرف، وكلمات كاملة فقط', () {
      expect(blankChunk('Hi! my name is Sara.', 'My name is ...'), 'Hi! _____ Sara.');
      expect(blankChunk('I lived in Gaza.', 'I live in ...'), isNull);
      expect(blankChunk('Really? That is fine.', 'Really? That\'s interesting.'), isNull);
      expect(blankChunk('anything', '...'), isNull);
    });
    test('ملء الفراغ بعد إظهار الإجابة', () {
      expect(fillBlank("Hi, I'm Sara. _____.", 'Nice to meet you.'), "Hi, I'm Sara. Nice to meet you.");
      expect(fillBlank('_____ Gaza.', 'I live in ...'), 'I live in Gaza.');
    });
  });

  group('الجدولة', () {
    final card = cardsForNoticedChunk(chunk('05'), unitId: unit.id, personalSentence: null, now: now).first;

    test('جيد على بطاقة جديدة: بعد 10 دقائق (خطوة التعلم الثانية)', () {
      final r = scheduler.review(card, Rating.good, at: now, durationMs: 4000);
      expect(r.card.isNew, isFalse);
      expect(r.card.fsrsCard.due, now.add(const Duration(minutes: 10)));
      expect(r.log.rating, Rating.good);
      expect(r.log.cardId, card.id);
      expect(r.log.durationMs, 4000);
      expect(card.isNew, isTrue, reason: 'البطاقة الأصلية لا تتغير');
    });
    test('سهل يقفز إلى أيام، ونسيت يعيدها بعد دقيقة', () {
      final easy = scheduler.review(card, Rating.easy, at: now);
      expect(easy.card.fsrsCard.due.difference(now).inDays, greaterThanOrEqualTo(1));
      final again = scheduler.review(card, Rating.again, at: now);
      expect(again.card.fsrsCard.due, now.add(const Duration(minutes: 1)));
    });
    test('معاينة الفواصل للأزرار الأربعة تتصاعد', () {
      final p = scheduler.preview(card, at: now);
      expect(p.keys, Rating.values);
      expect(p[Rating.again]! <= p[Rating.hard]!, isTrue);
      expect(p[Rating.hard]! <= p[Rating.good]!, isTrue);
      expect(p[Rating.good]! < p[Rating.easy]!, isTrue);
    });
    test('البطاقة "راسخة" بعد فاصل 21 يوماً فأكثر', () {
      var c = card;
      var t = now;
      for (var i = 0; i < 8 && !scheduler.isMature(c); i++) {
        c = scheduler.review(c, Rating.good, at: t).card;
        t = c.fsrsCard.due;
      }
      expect(scheduler.isMature(c), isTrue);
      expect(scheduler.isMature(card), isFalse);
    });
    test('الجدولة بعشوائية خفيفة تعمل أيضاً', () {
      final r = MemoryScheduler(config).review(card, Rating.good, at: now);
      expect(r.card.fsrsCard.due.isAfter(now), isTrue);
    });
    test('Rating.fromValue', () {
      expect(Rating.fromValue(3), Rating.good);
      expect(() => Rating.fromValue(9), throwsArgumentError);
      expect(Rating.good.labelAr, 'جيد');
    });
  });

  group('طابور المراجعة اليومي', () {
    StudyCard mk(String id, String unitId, {bool reviewed = true, Duration dueIn = Duration.zero, int created = 0}) {
      final base = cardForTappedChunk(
        Chunk(id: id, textEn: 'x $id', meaningAr: 'س', function: 'asking', cefr: 'A1', freqBand: 1, audio: 'a', image: null, examples: const []),
        unitId: unitId,
        now: now.add(Duration(seconds: created)),
      );
      if (!reviewed) return base;
      final reviewedCard = scheduler.review(base, Rating.good, at: now.subtract(const Duration(days: 3))).card;
      return reviewedCard.withDue(now.add(dueIn));
    }

    test('المستحق أولاً بترتيب موعده، ثم الجديد حتى الحد المتبقي', () {
      final cards = [
        mk('a', 'u1', dueIn: const Duration(hours: -1)),
        mk('b', 'u2', dueIn: const Duration(hours: -5)),
        mk('c', 'u1', dueIn: const Duration(hours: 4)), // غير مستحق بعد
        mk('n1', 'u3', reviewed: false, created: 1),
        mk('n2', 'u3', reviewed: false, created: 2),
        mk('n3', 'u3', reviewed: false, created: 3),
      ];
      final q = buildReviewQueue(cards, now: now, newAllowed: 2, config: config, limit: 10);
      expect(q.map((c) => c.id.split('#').first), ['b', 'a', 'n1', 'n2']);
    });

    test('لا بطاقات جديدة إذا تجاوز المستحق 60', () {
      final cards = [
        for (var i = 0; i < 61; i++) mk('d$i', 'u$i', dueIn: Duration(minutes: -i - 1)),
        mk('n', 'u', reviewed: false),
      ];
      final q = buildReviewQueue(cards, now: now, newAllowed: 10, config: config, limit: 100);
      expect(q.length, 61);
      expect(q.any((c) => c.isNew), isFalse);
    });

    test('لا تتتالى أكثر من بطاقتين من الوحدة نفسها ما دام هناك بديل', () {
      final cards = [
        for (var i = 0; i < 5; i++) mk('a$i', 'u1', dueIn: Duration(minutes: -10 + i)),
        mk('b0', 'u2', dueIn: const Duration(minutes: -1)),
        mk('b1', 'u2', dueIn: const Duration(seconds: -30)),
      ];
      final q = buildReviewQueue(cards, now: now, newAllowed: 0, config: config, limit: 10);
      final units = q.map((c) => c.unitId).toList();
      expect(units, ['u1', 'u1', 'u2', 'u1', 'u1', 'u2', 'u1']);
    });

    test('الحد الأقصى لعدد البطاقات في الخطوة', () {
      final cards = [for (var i = 0; i < 9; i++) mk('a$i', 'u$i', dueIn: Duration(minutes: -i - 1))];
      expect(buildReviewQueue(cards, now: now, newAllowed: 0, config: config, limit: 4).length, 4);
    });

    test('عدد المستحق', () {
      final cards = [mk('a', 'u', dueIn: const Duration(hours: -1)), mk('b', 'u', dueIn: const Duration(hours: 1)), mk('n', 'u', reviewed: false)];
      expect(dueCount(cards, now: now), 1);
      expect(newCount(cards), 1);
    });
  });

  group('اقتراح التقييم من النطق', () {
    Rating s(double ratio, double sec) => suggestRating(matchRatio: ratio, latencySec: sec, config: config.voice);
    test('قواعد الوثيقة', () {
      expect(s(1.0, 2.5), Rating.easy);
      expect(s(1.0, 3.0), Rating.easy);
      expect(s(1.0, 5.0), Rating.good);
      expect(s(1.0, 9.0), Rating.hard, reason: 'مطابقة كاملة لكنها بطيئة جداً');
      expect(s(0.6, 1.0), Rating.hard);
      expect(s(0.2, 1.0), Rating.again);
      expect(s(0.0, 0.0), Rating.again);
    });
    test('إعدادات النطق ناقصة تُرفض', () {
      final j = _read('assets/config/memory.config.json');
      expect(() => MemoryConfig.fromJson({...j}..remove('voiceRating')), throwsFormatException);
      expect(() => MemoryConfig.fromJson({...j, 'voiceRating': {'fullMatchRatio': 1}}), throwsFormatException);
    });
  });

  group('الإحصاءات', () {
    ReviewRecord log(int rating, int daysAgo) => ReviewRecord(
          cardId: 'c', rating: Rating.fromValue(rating), reviewedAt: now.subtract(Duration(days: daysAgo)), durationMs: null);

    test('نسبة الاستذكار على 30 يوماً: صعب فأعلى يُحسب صحيحاً', () {
      final logs = [log(1, 1), log(2, 2), log(3, 3), log(4, 4), log(1, 40)];
      expect(recallRate(logs, now: now, config: config), 0.75);
      expect(recallRate(const [], now: now, config: config), isNull);
    });

    test('بطاقات جديدة بدأت اليوم', () {
      final logs = [
        ReviewRecord(cardId: 'a', rating: Rating.good, reviewedAt: now.subtract(const Duration(hours: 1)), durationMs: null, wasNew: true),
        ReviewRecord(cardId: 'b', rating: Rating.good, reviewedAt: now.subtract(const Duration(days: 1)), durationMs: null, wasNew: true),
        ReviewRecord(cardId: 'c', rating: Rating.good, reviewedAt: now.subtract(const Duration(hours: 2)), durationMs: null),
      ];
      expect(newIntroducedOn(logs, day: now), 1);
    });

    test('سجل المراجعة يُحفظ ويُستعاد', () {
      final r = ReviewRecord(cardId: 'a', rating: Rating.hard, reviewedAt: now, durationMs: 1200, wasNew: true);
      final back = ReviewRecord.fromJson(jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>);
      expect(back.rating, Rating.hard);
      expect(back.reviewedAt, now);
      expect(back.wasNew, isTrue);
      expect(back.durationMs, 1200);
    });
  });
}
