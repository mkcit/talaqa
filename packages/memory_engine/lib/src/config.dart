/// محتوى `assets/config/memory.config.json`.
class MemoryConfig {
  const MemoryConfig({
    required this.desiredRetention,
    required this.learningSteps,
    required this.relearningSteps,
    required this.maximumIntervalDays,
    required this.enableFuzzing,
    required this.newCardsPerDay,
    required this.maxDueBeforeNoNew,
    required this.maxConsecutiveSameUnit,
    required this.matureIntervalDays,
    required this.recallWindowDays,
    required this.passingRating,
    required this.voice,
  });

  /// نسبة الاستبقاء المستهدفة (0.90 في الوثيقة).
  final double desiredRetention;
  final List<Duration> learningSteps;
  final List<Duration> relearningSteps;
  final int maximumIntervalDays;
  final bool enableFuzzing;

  /// البطاقات الجديدة يومياً حسب المستوى العام: 10 في A2، و15 في B1، و20 في B2.
  final Map<String, int> newCardsPerDay;

  /// تتوقف إضافة الجديد إذا تجاوزت المراجعات المستحقة هذا العدد.
  final int maxDueBeforeNoNew;

  /// المراجعة متداخلة: لا تتتالى أكثر من هذا العدد من الوحدة نفسها.
  final int maxConsecutiveSameUnit;

  /// البطاقة "راسخة" عند فاصل مراجعة بهذا العدد من الأيام فأكثر.
  final int matureIntervalDays;
  final int recallWindowDays;

  /// أدنى تقييم يُحسب استذكاراً صحيحاً (2 = صعب).
  final int passingRating;

  /// قواعد اقتراح التقييم من نطق المتعلم في بطاقات الإنتاج.
  final VoiceRatingConfig voice;

  int newCardsPerDayFor(String stageCode) {
    final v = newCardsPerDay[stageCode.split('.').first];
    if (v == null) throw ArgumentError.value(stageCode, 'stageCode', 'لا حد يومي لهذا المستوى');
    return v;
  }

  factory MemoryConfig.fromJson(Map<String, dynamic> j) {
    Never bad(String k) => throw FormatException('إعدادات الذاكرة: "$k" مفقود أو غير صالح');
    int i(String k) => j[k] is int ? j[k] as int : bad(k);
    List<Duration> minutes(String k) {
      final v = j[k];
      if (v is! List || v.any((e) => e is! int)) bad(k);
      return [for (final m in v) Duration(minutes: m as int)];
    }

    final retention = j['desiredRetention'];
    if (retention is! num || retention <= 0 || retention >= 1) bad('desiredRetention');
    final perDay = j['newCardsPerDay'];
    if (perDay is! Map<String, dynamic> || perDay.values.any((v) => v is! int)) bad('newCardsPerDay');
    final fuzz = j['enableFuzzing'];
    if (fuzz is! bool) bad('enableFuzzing');

    return MemoryConfig(
      desiredRetention: retention.toDouble(),
      learningSteps: minutes('learningStepsMinutes'),
      relearningSteps: minutes('relearningStepsMinutes'),
      maximumIntervalDays: i('maximumIntervalDays'),
      enableFuzzing: fuzz,
      newCardsPerDay: perDay.cast<String, int>(),
      maxDueBeforeNoNew: i('maxDueBeforeNoNew'),
      maxConsecutiveSameUnit: i('maxConsecutiveSameUnit'),
      matureIntervalDays: i('matureIntervalDays'),
      recallWindowDays: i('recallWindowDays'),
      passingRating: i('passingRating'),
      voice: VoiceRatingConfig.fromJson(j['voiceRating']),
    );
  }
}

/// مطابقة كاملة خلال 3 ثوانٍ = سهل، وخلال 6 = جيد، وجزئية = صعب، وبلا مطابقة = نسيت.
class VoiceRatingConfig {
  const VoiceRatingConfig({
    required this.fullMatchRatio,
    required this.partialMatchRatio,
    required this.easyWithinSec,
    required this.goodWithinSec,
  });

  final double fullMatchRatio;
  final double partialMatchRatio;
  final double easyWithinSec;
  final double goodWithinSec;

  factory VoiceRatingConfig.fromJson(Object? v) {
    if (v is! Map<String, dynamic>) throw const FormatException('إعدادات الذاكرة: "voiceRating" مفقود');
    double n(String k) {
      final x = v[k];
      if (x is num) return x.toDouble();
      throw FormatException('إعدادات الذاكرة: "voiceRating.$k" مفقود');
    }

    return VoiceRatingConfig(
      fullMatchRatio: n('fullMatchRatio'),
      partialMatchRatio: n('partialMatchRatio'),
      easyWithinSec: n('easyWithinSec'),
      goodWithinSec: n('goodWithinSec'),
    );
  }
}
