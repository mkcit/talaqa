import 'dart:math' as math;

/// كلمة من Whisper مع توقيتها بالثواني.
class TimedWord {
  const TimedWord(this.w, this.start, this.end);
  final String w;
  final double start;
  final double end;
}

/// مؤشرات الطلاقة المستخرجة من توقيتات الكلمات.
class FluencyMetrics {
  const FluencyMetrics({
    required this.wordCount,
    required this.speechDurationSec,
    required this.wpm,
    required this.runCount,
    required this.meanLengthOfRun,
    required this.pauseCount,
    required this.pausesPerMin,
    required this.fillerCount,
    required this.l1IntrusionCount,
  });

  static const empty = FluencyMetrics(
    wordCount: 0,
    speechDurationSec: 0,
    wpm: 0,
    runCount: 0,
    meanLengthOfRun: 0,
    pauseCount: 0,
    pausesPerMin: 0,
    fillerCount: 0,
    l1IntrusionCount: 0,
  );

  /// الكلمات الإنجليزية الفعلية (بلا تردد ولا كلمات عربية).
  final int wordCount;

  /// من بداية أول كلمة إلى نهاية آخر كلمة، بما فيها التوقفات الداخلية.
  final double speechDurationSec;
  final double wpm;
  final int runCount;
  final double meanLengthOfRun;
  final int pauseCount;
  final double pausesPerMin;
  final int fillerCount;
  final int l1IntrusionCount;
}

final _edgePunctuation = RegExp(r"^[^\p{L}\p{N}']+|[^\p{L}\p{N}']+$", unicode: true);
final _arabicLetter = RegExp(r'[؀-ۿ]');

/// توحيد الكلمة للمقارنة: حذف المسافات وعلامات الترقيم على الطرفين وتصغير الحروف.
String normalizeToken(String word) => word.trim().toLowerCase().replaceAll(_edgePunctuation, '');

/// يستخرج مؤشرات الطلاقة وفق "الخوارزمية 2" في الوثيقة:
/// - التوقف: فجوة بين نهاية كلمة وبداية التالية أطول من [pauseThresholdSec].
/// - كلمات التردد تملأ الصمت فلا تُعدّ توقفاً، لكنها لا تدخل عدد الكلمات.
/// - المقطع المتصل: الكلمات بين توقفين؛ ولا يُحسب مقطع بلا كلمات فعلية.
/// - الكلمات العربية المقحمة تُعدّ منفصلة.
FluencyMetrics extractFluencyMetrics(
  List<TimedWord> words, {
  required double pauseThresholdSec,
  required Set<String> fillers,
  Set<String> l1Intrusions = const {},
}) {
  final tokens = [
    for (final t in words)
      if (normalizeToken(t.w).isNotEmpty) t,
  ]..sort((a, b) => a.start.compareTo(b.start));
  if (tokens.isEmpty) return FluencyMetrics.empty;

  var wordCount = 0;
  var fillerCount = 0;
  var l1Count = 0;
  var pauseCount = 0;
  var runCount = 0;
  var wordsInRun = 0;

  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    if (i > 0 && token.start - tokens[i - 1].end > pauseThresholdSec) {
      pauseCount++;
      if (wordsInRun > 0) {
        runCount++;
        wordsInRun = 0;
      }
    }
    final n = normalizeToken(token.w);
    if (fillers.contains(n)) {
      fillerCount++;
    } else if (l1Intrusions.contains(n) || _arabicLetter.hasMatch(n)) {
      l1Count++;
    } else {
      wordCount++;
      wordsInRun++;
    }
  }
  if (wordsInRun > 0) runCount++;

  final lastEnd = tokens.map((t) => t.end).reduce(math.max);
  final duration = lastEnd - tokens.first.start;
  final minutes = duration / Duration.secondsPerMinute;

  return FluencyMetrics(
    wordCount: wordCount,
    speechDurationSec: duration,
    wpm: minutes > 0 ? wordCount / minutes : 0,
    runCount: runCount,
    meanLengthOfRun: runCount > 0 ? wordCount / runCount : 0,
    pauseCount: pauseCount,
    pausesPerMin: minutes > 0 ? pauseCount / minutes : 0,
    fillerCount: fillerCount,
    l1IntrusionCount: l1Count,
  );
}
