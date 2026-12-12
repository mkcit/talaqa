import 'config.dart';

/// الثقة في تقدير المستوى. لا تُفتح بوابة انتقال بثقة منخفضة.
enum Confidence {
  low('منخفضة'),
  normal('عادية');

  const Confidence(this.labelAr);
  final String labelAr;
}

/// "منخفضة" إذا كانت عينات الكلام في النافذة الزمنية أقل من الحد الأدنى،
/// أو مجموع الكلام المسجل أقل من الدقائق المطلوبة.
Confidence assessConfidence({
  required int samplesInWindow,
  required double speechMinutesInWindow,
  required ConfidenceConfig config,
}) {
  if (samplesInWindow < config.minSamples ||
      speechMinutesInWindow < config.minSpeechMinutes) {
    return Confidence.low;
  }
  return Confidence.normal;
}
