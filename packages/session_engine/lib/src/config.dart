import 'package:curriculum/curriculum.dart';

/// خطوة في جلسة الحد الأدنى.
class MinimumStep {
  const MinimumStep(this.type, this.minutes);
  final StepType type;
  final int minutes;
}

/// محتوى `assets/config/session.config.json`.
class SessionConfig {
  const SessionConfig({
    required this.minimumSteps,
    required this.reviewSecondsPerCard,
    required this.maxReviewMinutes,
    required this.checkpointSeconds,
    required this.partnerMaxWords,
  });

  /// جلسة الحد الأدنى: إحماء الذاكرة 5 دقائق ثم المحاكاة 5 دقائق (قرار معتمد).
  final List<MinimumStep> minimumSteps;
  final int reviewSecondsPerCard;
  final int maxReviewMinutes;

  /// كل كم ثانية يُحفظ موضع الجلسة، فلا يضيع عند انقطاع مفاجئ أكثر من ذلك.
  final int checkpointSeconds;

  /// أقصى طول لرد شريك المحادثة، حسب المستوى العام (A2، B1، B2).
  final Map<String, int> partnerMaxWords;

  int partnerMaxWordsFor(String stageCode) {
    final band = stageCode.split('.').first;
    final v = partnerMaxWords[band];
    if (v == null) throw ArgumentError.value(stageCode, 'stageCode', 'لا يوجد طول رد لهذا المستوى');
    return v;
  }

  factory SessionConfig.fromJson(Map<String, dynamic> j) {
    int i(Map<String, dynamic> m, String k) {
      final v = m[k];
      if (v is int) return v;
      throw FormatException('إعدادات الجلسة: "$k" يجب أن يكون عدداً صحيحاً');
    }

    final min = j['minimumSession'];
    if (min is! Map<String, dynamic> || min['steps'] is! List) {
      throw const FormatException('إعدادات الجلسة: minimumSession.steps مفقود');
    }
    final steps = <MinimumStep>[];
    for (final s in min['steps'] as List) {
      final m = s as Map<String, dynamic>;
      final type = m['type'] is String ? StepType.tryParse(m['type'] as String) : null;
      if (type == null) throw FormatException('إعدادات الجلسة: نوع خطوة غير معروف "${m['type']}"');
      steps.add(MinimumStep(type, i(m, 'minutes')));
    }

    final words = j['partnerMaxWords'];
    if (words is! Map<String, dynamic>) {
      throw const FormatException('إعدادات الجلسة: partnerMaxWords مفقود');
    }
    return SessionConfig(
      minimumSteps: List.unmodifiable(steps),
      reviewSecondsPerCard: i(j, 'reviewSecondsPerCard'),
      maxReviewMinutes: i(j, 'maxReviewMinutes'),
      checkpointSeconds: i(j, 'checkpointSeconds'),
      partnerMaxWords: {for (final k in words.keys) k: i(words, k)},
    );
  }
}
