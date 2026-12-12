import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

void main() {
  test('مثال الوثيقة: كلمتان لم تصلا من تسع = وضوح 78%', () {
    final r = alignWords("I'm from Nablus, but I live in Gaza now.", "I'm from Nablus but I life Gaza now");
    expect(r.referenceCount, 9);
    expect(r.matchedCount, 7);
    expect(r.clarityPct.round(), 78);
    final statuses = [for (final w in r.words) w.status];
    expect(statuses, [
      WordStatus.matched, WordStatus.matched, WordStatus.matched, WordStatus.matched, WordStatus.matched,
      WordStatus.substituted, WordStatus.missing, WordStatus.matched, WordStatus.matched,
    ]);
    expect(r.words[5].reference, 'live');
    expect(r.words[5].heard, 'life');
    expect(r.words[2].reference, 'Nablus,', reason: 'الكلمة الأصلية تُعرض كما هي بعلامتها');
  });

  test('تطابق كامل، وحالة الأحرف والترقيم لا تهم', () {
    final r = alignWords('Nice to meet you.', 'nice to meet you');
    expect(r.clarityPct, 100);
    expect(r.extra, isEmpty);
  });

  test('كلمات زائدة لا تُنقص الوضوح لكنها تُسجل', () {
    final r = alignWords('My name is', 'um my name is Mohammed');
    expect(r.matchedCount, 3);
    expect(r.clarityPct, 100);
    expect(r.extra, ['um', 'Mohammed']);
  });

  test('لا شيء مسموع', () {
    final r = alignWords('How about you?', '');
    expect(r.matchedCount, 0);
    expect(r.words.every((w) => w.status == WordStatus.missing), isTrue);
    expect(r.clarityPct, 0);
  });

  test('نص أصلي فارغ', () {
    final r = alignWords('  ', 'hello');
    expect(r.referenceCount, 0);
    expect(r.clarityPct, 0);
    expect(r.extra, ['hello']);
  });

  test('نسبة مطابقة جزء من العبارة', () {
    expect(matchRatio('I live in ...', 'I live in Gaza'), 1.0);
    expect(matchRatio('Could you say that again, please?', 'could you say again'), closeTo(4 / 6, 1e-9));
    expect(matchRatio('...', 'anything'), 0.0);
  });
}
