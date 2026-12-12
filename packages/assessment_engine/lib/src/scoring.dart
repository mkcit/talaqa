import 'dart:math' as math;

import 'config.dart';
import 'dimension.dart';

/// متوسط أرقام المستوى للمؤشرات الموضوعية في بُعد واحد.
double objectiveMean(List<double> levels) {
  if (levels.isEmpty) {
    throw ArgumentError.value(levels, 'levels', 'لا توجد مؤشرات موضوعية');
  }
  return levels.reduce((a, b) => a + b) / levels.length;
}

/// الخطوة 2: درجة البُعد في الجلسة.
///
///   D = w · متوسط المؤشرات الموضوعية + (1 − w) · تقدير Claude
///
/// إن غاب تقدير Claude (كبُعد النطق، أو تقييم لم يُلصق بعد) فالدرجة هي
/// المتوسط الموضوعي وحده، وإن غابت المؤشرات فهي تقدير Claude وحده.
double dimensionScore(List<double> objective, double? ai, double w) {
  if (w < 0 || w > 1) {
    throw ArgumentError.value(w, 'w', 'الوزن يجب أن يكون بين 0 و1');
  }
  if (objective.isEmpty) {
    if (ai == null) {
      throw ArgumentError('لا توجد مؤشرات موضوعية ولا تقدير من Claude');
    }
    return ai;
  }
  final mean = objectiveMean(objective);
  if (ai == null) return mean;
  return w * mean + (1 - w) * ai;
}

/// نتيجة بُعد واحد في جلسة واحدة، مع علامة "بحاجة لمراجعة".
class DimensionSessionResult {
  const DimensionSessionResult({
    required this.dimension,
    required this.score,
    required this.objectiveMean,
    required this.ai,
    required this.needsReview,
  });

  final Dimension dimension;

  /// null عندما يكون التسجيل بحاجة لمراجعة، فلا يدخل الحساب.
  final double? score;
  final double? objectiveMean;
  final double? ai;
  final bool needsReview;
}

/// يطبّق الخطوة 2 بقواعد الإعدادات: وزن البُعد، وقاعدة الاختلاف.
/// إذا اختلف التقديران بأكثر من [AssessmentConfig.aiDisagreementThreshold]
/// يُعلَّم التسجيل "بحاجة لمراجعة" ولا تُحسب له درجة.
DimensionSessionResult scoreDimensionSession({
  required Dimension dimension,
  required List<double> objectiveLevels,
  required double? ai,
  required AssessmentConfig config,
}) {
  final mean = objectiveLevels.isEmpty ? null : objectiveMean(objectiveLevels);
  final review =
      mean != null && ai != null && (mean - ai).abs() > config.aiDisagreementThreshold;
  return DimensionSessionResult(
    dimension: dimension,
    score: review
        ? null
        : dimensionScore(objectiveLevels, ai, config.objectiveWeightFor(dimension)),
    objectiveMean: mean,
    ai: ai,
    needsReview: review,
  );
}

/// الخطوة 3: التنعيم بمتوسط متحرك أُسّي.
///
///   S_new = S_old + α · (D − S_old)
///
/// أول جلسة (لا رصيد سابق) تأخذ درجتها كما هي.
double smooth(double? prev, double current, double alpha) {
  if (alpha <= 0 || alpha > 1) {
    throw ArgumentError.value(alpha, 'alpha', 'معامل التنعيم يجب أن يكون في (0، 1]');
  }
  if (prev == null) return current;
  return prev + alpha * (current - prev);
}

/// الخطوة 4: المستوى الكلي، ثم قاعدة الحلقة الأضعف:
///
///   L = Σ W_d · S_d
///   L_shown = min(L, أضعف بُعد + الهامش)
({double overall, double shown}) overallLevel(
  Map<Dimension, double> s,
  Map<Dimension, double> weights, {
  required double weakestLinkMargin,
}) {
  var total = 0.0;
  for (final d in Dimension.values) {
    final sd = s[d];
    final wd = weights[d];
    if (sd == null) throw ArgumentError('رصيد بُعد ${d.labelAr} مفقود');
    if (wd == null) throw ArgumentError('وزن بُعد ${d.labelAr} مفقود');
    total += wd * sd;
  }
  final weakest = s.values.reduce(math.min);
  return (overall: total, shown: math.min(total, weakest + weakestLinkMargin));
}

/// البُعد الذي سيرفع المستوى أكثر من غيره الآن.
Dimension weakestDimension(Map<Dimension, double> s) {
  if (s.isEmpty) throw ArgumentError('لا توجد أبعاد');
  return s.entries.reduce((a, b) => b.value < a.value ? b : a).key;
}
