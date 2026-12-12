import 'config.dart';
import 'confidence.dart';
import 'dimension.dart';
import 'evaluation.dart' show evaluatedDimensions;
import 'level_scale.dart';
import 'scoring.dart';

/// ما جُمع في يوم واحد: مستويات المؤشرات الموضوعية (m لكل عيّنة) لكل بُعد،
/// ومتوسط تقدير المقيّم لكل بُعد، وكمية الكلام.
class DaySample {
  const DaySample({
    required this.day,
    required this.objective,
    required this.ai,
    required this.speechSamples,
    required this.speechMinutes,
  });
  final DateTime day;
  final Map<Dimension, List<double>> objective;
  final Map<Dimension, double> ai;
  final int speechSamples;
  final double speechMinutes;
}

/// الحالة بعد يوم: الرصيد المنعَّم لكل بُعد، والمستوى الكلي إن اكتملت الأبعاد.
class DayLevel {
  const DayLevel({
    required this.day,
    required this.smoothed,
    required this.needsReview,
    required this.level,
    required this.reading,
    required this.weakest,
    required this.confidence,
  });
  final DateTime day;
  final Map<Dimension, double> smoothed;
  final Set<Dimension> needsReview;
  final ({double overall, double shown})? level;
  final LevelReading? reading;
  final Dimension? weakest;
  final Confidence confidence;

  List<Dimension> get missing => [for (final d in Dimension.values) if (!smoothed.containsKey(d)) d];
}

class LevelHistory {
  const LevelHistory(this.days);
  final List<DayLevel> days;

  /// آخر يوم له مستوى كلي.
  DayLevel? get latest => days.reversed.where((d) => d.level != null).firstOrNull;

  /// آخر رصيد لكل بُعد (قد لا تكتمل الأبعاد).
  Map<Dimension, double> get current => days.isEmpty ? const {} : days.last.smoothed;
}

/// يعيد بناء المستوى يوماً يوماً من العيّنات المحفوظة، بالإعدادات الحالية.
/// لأنه يُحسب من السجل كاملاً، يكفي تعديل العتبات ليتغير التاريخ كله (FR-32).
LevelHistory computeLevelHistory(List<DaySample> samples, AssessmentConfig config) {
  final sorted = [...samples]..sort((a, b) => a.day.compareTo(b.day));
  final s = <Dimension, double>{};
  final out = <DayLevel>[];
  for (final (i, day) in sorted.indexed) {
    final review = <Dimension>{};
    for (final d in Dimension.values) {
      final objective = day.objective[d] ?? const <double>[];
      final ai = evaluatedDimensions.contains(d) ? day.ai[d] : null;
      if (objective.isEmpty && ai == null) continue;
      final r = scoreDimensionSession(dimension: d, objectiveLevels: objective, ai: ai, config: config);
      if (r.needsReview) {
        review.add(d);
        continue;
      }
      s[d] = smooth(s[d], r.score!, config.smoothingAlpha);
    }
    final complete = s.length == Dimension.values.length;
    final level = complete
        ? overallLevel(s, config.dimensionWeights, weakestLinkMargin: config.weakestLinkMargin)
        : null;

    final windowStart = day.day.subtract(Duration(days: config.confidence.windowDays));
    var samplesIn = 0;
    var minutesIn = 0.0;
    for (final prev in sorted.take(i + 1)) {
      if (prev.day.isAfter(windowStart)) {
        samplesIn += prev.speechSamples;
        minutesIn += prev.speechMinutes;
      }
    }
    out.add(DayLevel(
      day: day.day,
      smoothed: Map.unmodifiable(Map.of(s)),
      needsReview: review,
      level: level,
      reading: level == null ? null : readLevel(level.shown, config),
      weakest: complete ? weakestDimension(s) : null,
      confidence: assessConfidence(samplesInWindow: samplesIn, speechMinutesInWindow: minutesIn, config: config.confidence),
    ));
  }
  return LevelHistory(out);
}
