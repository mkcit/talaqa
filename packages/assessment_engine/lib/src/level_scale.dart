import 'dart:math' as math;

import 'config.dart';

/// تقريب رقم المستوى كما يُعرض للمتعلم.
double roundForDisplay(double value, int decimals) {
  final f = math.pow(10, decimals);
  return (value * f).round() / f;
}

/// قراءة رقم المستوى بلغة CEFR: المرحلة والنسبة المقطوعة منها.
class LevelReading {
  const LevelReading({
    required this.value,
    required this.stageCode,
    required this.progressInStage,
  });

  /// الرقم المعروض بعد التقريب.
  final double value;
  final String stageCode;

  /// من 0 إلى 1؛ null في المرحلة الأخيرة (C1) لأنها بلا نهاية.
  final double? progressInStage;
}

/// يُقرَّب الرقم للعرض أولاً، ثم تُحدَّد المرحلة والنسبة منه، حتى يطابق ما
/// يراه المتعلم الحساب الذي يُشرح له (2.67 ← (2.67 − 2.5) ÷ 0.5 = 34%).
LevelReading readLevel(double shown, AssessmentConfig config) {
  final v = roundForDisplay(shown, config.displayDecimals);
  final stages = config.stages;
  var idx = 0;
  for (var i = 0; i < stages.length; i++) {
    if (v >= stages[i].min) idx = i;
  }
  double? progress;
  if (idx + 1 < stages.length) {
    final start = stages[idx].min;
    final end = stages[idx + 1].min;
    progress = ((v - start) / (end - start)).clamp(0.0, 1.0).toDouble();
  }
  return LevelReading(value: v, stageCode: stages[idx].code, progressInStage: progress);
}
