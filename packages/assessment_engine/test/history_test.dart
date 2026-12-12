import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  final config = loadRealConfig();
  DateTime d(int day) => DateTime.utc(2026, 12, day);

  /// يوم فيه كل الأبعاد بمستوى موضوعي واحد [m] وتقدير مقيّم [ai].
  DaySample full(int day, double m, {double? ai, int samples = 1, double minutes = 2}) => DaySample(
        day: d(day),
        objective: {for (final dim in Dimension.values) dim: [m]},
        ai: {if (ai != null) for (final dim in evaluatedDimensions) dim: ai},
        speechSamples: samples,
        speechMinutes: minutes,
      );

  test('بلا أيام: لا شيء', () {
    final h = computeLevelHistory(const [], config);
    expect(h.days, isEmpty);
    expect(h.latest, isNull);
    expect(h.current, isEmpty);
  });

  test('اليوم الأول يؤخذ كما هو، والمستوى يظهر حين تكتمل الأبعاد الستة', () {
    final h = computeLevelHistory([full(1, 2.0)], config);
    final day = h.days.single;
    expect(day.smoothed.length, 6);
    expect(day.smoothed[Dimension.fluency], 2.0);
    expect(day.level!.overall, closeTo(2.0, 1e-9));
    expect(day.reading!.stageCode, 'A2.1');
    expect(h.latest, same(day));
  });

  test('التنعيم عبر الأيام بالمعامل من الإعدادات، والترتيب بالتاريخ لا بالإدخال', () {
    final h = computeLevelHistory([full(3, 3.0), full(1, 2.0)], config);
    expect(h.days.map((x) => x.day), [d(1), d(3)]);
    final a = config.smoothingAlpha;
    expect(h.days.last.smoothed[Dimension.fluency], closeTo(2.0 + a * (3.0 - 2.0), 1e-9));
    expect(h.current[Dimension.fluency], h.days.last.smoothed[Dimension.fluency]);
  });

  test('تقدير المقيّم يُمزج بالوزن، والخلاف الكبير يُعلَّم ولا يُحسب', () {
    final w = config.objectiveWeightFor(Dimension.accuracy);
    final h = computeLevelHistory([full(1, 2.0, ai: 3.0)], config);
    expect(h.days.single.smoothed[Dimension.accuracy], closeTo(w * 2.0 + (1 - w) * 3.0, 1e-9));
    expect(h.days.single.smoothed[Dimension.phonology], 2.0, reason: 'النطق بلا تقدير مقيّم');

    final far = computeLevelHistory([full(1, 2.0), full(2, 2.0, ai: 2.0 + config.aiDisagreementThreshold + 0.5)], config);
    final day2 = far.days.last;
    expect(day2.needsReview, containsAll(evaluatedDimensions));
    expect(day2.smoothed[Dimension.fluency], 2.0, reason: 'اليوم المعلَّم لا يغيّر الرصيد');
  });

  test('بُعد ناقص: الأبعاد المتاحة تُعرض، والمستوى الكلي ينتظر', () {
    final h = computeLevelHistory([
      DaySample(day: d(1), objective: {Dimension.phonology: [2.5]}, ai: const {}, speechSamples: 4, speechMinutes: 1),
    ], config);
    expect(h.days.single.smoothed, {Dimension.phonology: 2.5});
    expect(h.days.single.level, isNull);
    expect(h.days.single.missing, hasLength(5));
    expect(h.latest, isNull, reason: 'لا مستوى كلي بعد');
  });

  test('تقدير المقيّم وحده يكفي لبُعد بلا مؤشر موضوعي', () {
    final h = computeLevelHistory([
      DaySample(day: d(1), objective: const {}, ai: {Dimension.interaction: 2.2}, speechSamples: 1, speechMinutes: 1),
    ], config);
    expect(h.days.single.smoothed[Dimension.interaction], 2.2);
  });

  test('الحلقة الأضعف والثقة في نافذة الأيام', () {
    final objective = {for (final dim in Dimension.values) dim: [3.0]}..[Dimension.phonology] = [2.0];
    final h = computeLevelHistory([
      DaySample(day: d(1), objective: objective, ai: const {}, speechSamples: 1, speechMinutes: 1),
    ], config);
    final day = h.days.single;
    expect(day.level!.shown, closeTo(2.0 + config.weakestLinkMargin, 1e-9));
    expect(day.weakest, Dimension.phonology);
    expect(day.confidence, Confidence.low);

    final many = computeLevelHistory([
      for (var i = 1; i <= 3; i++) full(i, 2.0, samples: 1, minutes: 2),
    ], config);
    expect(many.days.last.confidence, Confidence.normal);
    final old = computeLevelHistory([full(1, 2.0, samples: 5, minutes: 10), full(28, 2.0, samples: 1, minutes: 1)], config);
    expect(old.days.last.confidence, Confidence.low, reason: 'ما خرج من النافذة لا يُحسب');
  });
}
