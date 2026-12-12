import 'package:assessment_engine/assessment_engine.dart';

/// "المثال المحسوب الكامل" في وثيقة التطوير: المدخلات والنتائج المتوقعة.
/// يُشغَّل على الجهاز نفسه ليثبت أن محرك القياس يعمل على أندرويد وويندوز.
class WorkedExampleLine {
  const WorkedExampleLine(this.labelAr, this.computed, this.expected);
  final String labelAr;
  final double computed;
  final double expected;

  bool get matches => computed == expected;
}

List<WorkedExampleLine> runWorkedExample(AssessmentConfig cfg) {
  double r(double v) => roundForDisplay(v, cfg.displayDecimals);
  double level(String key, double raw) =>
      toLevelValue(raw, cfg.metrics[key]!.thresholds, scaleMin: cfg.scaleMin);

  final rate = level('speechRateWpm', 88);
  final run = level('meanLengthOfRun', 5.0);
  final pauses = level('pausesPerMin', 14);
  final objective = [rate, run, pauses];
  final d = dimensionScore(objective, 3.0, cfg.objectiveWeightFor(Dimension.fluency));
  final s = smooth(2.60, d, cfg.smoothingAlpha);
  final overall = overallLevel(const {
    Dimension.fluency: 2.66,
    Dimension.range: 2.90,
    Dimension.interaction: 2.70,
    Dimension.accuracy: 2.40,
    Dimension.phonology: 2.50,
    Dimension.coherence: 2.80,
  }, cfg.dimensionWeights, weakestLinkMargin: cfg.weakestLinkMargin);

  return [
    WorkedExampleLine('سرعة الكلام 88 كلمة/دقيقة', r(rate), 2.77),
    WorkedExampleLine('طول المقطع المتصل 5 كلمات', r(run), 2.75),
    WorkedExampleLine('التوقفات 14 في الدقيقة', r(pauses), 2.67),
    WorkedExampleLine('المتوسط الموضوعي', r(objectiveMean(objective)), 2.73),
    WorkedExampleLine('درجة البُعد مع تقدير Claude', r(d), 2.81),
    WorkedExampleLine('الرصيد بعد التنعيم', r(s), 2.66),
    WorkedExampleLine('المستوى المعروض', r(overall.shown), 2.67),
  ];
}
