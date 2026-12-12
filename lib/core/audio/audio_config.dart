/// إعدادات الصوت من assets/config/audio.config.json.
class AudioConfig {
  const AudioConfig({
    required this.sampleRate,
    required this.recognitionLang,
    required this.ttsLang,
    required this.deviceVoiceWpm,
    required this.maxTakeSec,
    required this.maxFinalTaskSec,
    required this.stopGraceMs,
    required this.voiceHints,
    required this.excludedVoices,
    required this.rateMin,
    required this.rateMax,
    required this.rateStep,
    required this.rateDefault,
    required this.rateSampleText,
    this.remoteBaseUrl = 'https://mkcit.github.io/talaqa/',
    this.clipsDir = 'audio/',
    this.packsDir = 'packs/',
  });

  final int sampleRate;
  final String recognitionLang;
  final String ttsLang;

  /// سرعة صوت الجهاز التقريبية عند معدّله الطبيعي، لنقرّبه من سرعة المرحلة.
  final double deviceVoiceWpm;

  /// أقصى طول لتسجيل جملة أو إجابة قصيرة.
  final int maxTakeSec;
  final int maxFinalTaskSec;

  /// كم ننتظر محرك التعرّف ليُسلِّم آخر كلماته بعد الإيقاف.
  final int stopGraceMs;

  /// لصوت الجهاز حين لا يوجد مقطع جاهز: أسماء مفضّلة بالترتيب، وأصوات مستبعدة.
  final List<String> voiceHints;
  final List<String> excludedVoices;

  /// حدود سرعة الصوت التي يختارها المتعلم (مضاعِف لسرعة المرحلة)، وجملة التجربة.
  final double rateMin;
  final double rateMax;
  final double rateStep;
  final double rateDefault;
  final String rateSampleText;

  /// مكان المقاطع على الموقع: ملفات مفردة للويب، وحزمة لكل مرحلة للتطبيق المثبّت.
  final String remoteBaseUrl;
  final String clipsDir;
  final String packsDir;

  factory AudioConfig.fromJson(Map<String, dynamic> j) {
    T need<T>(String k) {
      final v = j[k];
      if (v is T) return v;
      throw FormatException('إعدادات الصوت: "$k" مفقود أو من نوع خاطئ');
    }

    return AudioConfig(
      sampleRate: need<int>('sampleRate'),
      recognitionLang: need<String>('recognitionLang'),
      ttsLang: need<String>('ttsLang'),
      deviceVoiceWpm: need<num>('deviceVoiceWpm').toDouble(),
      maxTakeSec: need<int>('maxTakeSec'),
      maxFinalTaskSec: need<int>('maxFinalTaskSec'),
      stopGraceMs: need<int>('stopGraceMs'),
      voiceHints: [for (final x in need<List<dynamic>>('voiceHints')) x as String],
      excludedVoices: [for (final x in need<List<dynamic>>('excludedVoices')) x as String],
      rateMin: (need<Map<String, dynamic>>('rate')['min'] as num).toDouble(),
      rateMax: (need<Map<String, dynamic>>('rate')['max'] as num).toDouble(),
      rateStep: (need<Map<String, dynamic>>('rate')['step'] as num).toDouble(),
      rateDefault: (need<Map<String, dynamic>>('rate')['default'] as num).toDouble(),
      rateSampleText: need<Map<String, dynamic>>('rate')['sampleText'] as String,
      remoteBaseUrl: need<Map<String, dynamic>>('remote')['baseUrl'] as String,
      clipsDir: need<Map<String, dynamic>>('remote')['clipsDir'] as String,
      packsDir: need<Map<String, dynamic>>('remote')['packsDir'] as String,
    );
  }
}

/// سرعة كلام المرحلة من assets/config/speech.profiles.json.
class SpeechProfile {
  const SpeechProfile({required this.stageCode, required this.wpm, required this.slowWpm});
  final String stageCode;
  final double wpm;
  final double slowWpm;

  static SpeechProfile fromProfiles(Map<String, dynamic> j, String stageCode) {
    final p = (j['stages'] as Map<String, dynamic>?)?[stageCode];
    if (p is! Map) throw FormatException('سرعات الكلام: لا ملف للمرحلة $stageCode');
    return SpeechProfile(
      stageCode: stageCode,
      wpm: (p['wpm'] as num).toDouble(),
      slowWpm: (p['slowWpm'] as num).toDouble(),
    );
  }

  /// معامل سرعة صوت الجهاز (1 = طبيعي) ليقارب سرعة المرحلة، بين النصف والطبيعي.
  double deviceRate(double deviceVoiceWpm, {required bool slow}) =>
      ((slow ? slowWpm : wpm) / deviceVoiceWpm).clamp(0.5, 1.0);
}
