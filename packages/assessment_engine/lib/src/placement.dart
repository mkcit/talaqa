import 'dart:math' as math;

/// مهمة كلام في اختبار تحديد المستوى.
class PlacementTask {
  const PlacementTask({required this.id, required this.promptAr, required this.promptEn, required this.maxSec});
  final String id;
  final String promptAr;
  final String promptEn;
  final int maxSec;
}

/// نص استماع في اختبار تحديد المستوى، بمستواه وأسئلته.
class ListeningItem {
  const ListeningItem({required this.stage, required this.transcript, required this.questions});
  final String stage;
  final String transcript;
  final List<({String q, List<String> options, int answer})> questions;
}

/// إعدادات اختبار تحديد المستوى من assets/config/placement.json.
class PlacementConfig {
  PlacementConfig({
    required this.bandSize,
    required this.bands,
    required this.pseudowords,
    required this.maxFalseAlarmRate,
    required this.stageByVocab,
    required this.speakingTasks,
    this.listening = const [],
    this.listeningPassMin = 2,
    this.stageOrder = const [],
  }) : items = _mix([...bands.expand((b) => b), ...pseudowords]);

  final int bandSize;
  final List<List<String>> bands;
  final List<String> pseudowords;
  final double maxFalseAlarmRate;
  final List<({int min, String stage})> stageByVocab;
  final List<PlacementTask> speakingTasks;

  /// نصوص الاستماع من الأسهل للأصعب؛ يتوقف الاختبار عند أول نص لم يُفهم.
  final List<ListeningItem> listening;

  /// أقل عدد إجابات صحيحة ليُعدّ النص مفهوماً.
  final int listeningPassMin;

  /// ترتيب المراحل من الأدنى للأعلى، لأخذ الأدنى بين المفردات والاستماع.
  final List<String> stageOrder;

  /// البنود بترتيب ممزوج ثابت (بذرة ثابتة) حتى يتكرر الاختبار نفسه.
  final List<String> items;

  static List<String> _mix(List<String> all) => all..shuffle(math.Random(7));

  factory PlacementConfig.fromJson(Map<String, dynamic> j) {
    T need<T>(String k) {
      final v = j[k];
      if (v is T) return v;
      throw FormatException('اختبار المستوى: "$k" مفقود');
    }

    final stages = [
      for (final s in need<List<dynamic>>('stageByVocab')) (min: (s['min'] as num).toInt(), stage: s['stage'] as String),
    ];
    if (stages.isEmpty || stages.first.min != 0) throw const FormatException('اختبار المستوى: stageByVocab يبدأ من 0');
    return PlacementConfig(
      bandSize: need<int>('bandSize'),
      bands: [for (final b in need<List<dynamic>>('bands')) [for (final w in b as List) w as String]],
      pseudowords: [for (final w in need<List<dynamic>>('pseudowords')) w as String],
      maxFalseAlarmRate: need<num>('maxFalseAlarmRate').toDouble(),
      stageByVocab: stages,
      speakingTasks: [
        for (final t in need<List<dynamic>>('speakingTasks'))
          PlacementTask(
            id: t['id'] as String,
            promptAr: t['promptAr'] as String,
            promptEn: t['promptEn'] as String,
            maxSec: (t['maxSec'] as num).toInt(),
          ),
      ],
      listening: [
        for (final l in (j['listening'] as List<dynamic>? ?? const []))
          ListeningItem(
            stage: l['stage'] as String,
            transcript: l['transcript'] as String,
            questions: [
              for (final q in l['questions'] as List)
                (q: q['q'] as String, options: [for (final o in q['options'] as List) o as String], answer: q['answer'] as int),
            ],
          ),
      ],
      listeningPassMin: (j['listeningPassMin'] as num?)?.toInt() ?? 2,
      stageOrder: [for (final s in (j['stageOrder'] as List<dynamic>? ?? const [])) s as String],
    );
  }
}

/// مستوى الاستماع: أعلى نص فُهم قبل أول نص لم يُفهم. [correct] عدد الصحيح لكل نص أُجيب عنه بالترتيب.
String scoreListening(List<int> correct, PlacementConfig c) {
  var stage = c.listening.first.stage;
  for (final (i, n) in correct.indexed) {
    if (n < c.listeningPassMin) break;
    stage = c.listening[i].stage;
  }
  return stage;
}

/// البداية المقترحة: الأدنى بين المفردات والاستماع، فالبداية الأسهل أقل ضرراً من الأصعب.
String combinedStage(String vocab, String? listening, PlacementConfig c) {
  if (listening == null || c.stageOrder.isEmpty) return vocab;
  final a = c.stageOrder.indexOf(vocab), b = c.stageOrder.indexOf(listening);
  if (a < 0 || b < 0) return vocab;
  return c.stageOrder[math.min(a, b)];
}

class VocabularyResult {
  const VocabularyResult({required this.estimate, required this.falseAlarmRate, required this.reliable, required this.stage});

  /// تقدير عدد الكلمات المعروفة.
  final double estimate;
  final double falseAlarmRate;

  /// false إن قال المتعلم «أعرف» لكثير من الكلمات المخترعة.
  final bool reliable;
  final String stage;
}

/// يقدّر حجم المفردات من الكلمات التي قال المتعلم إنه يعرفها.
VocabularyResult scoreVocabulary(Set<String> known, PlacementConfig c) {
  final f = c.pseudowords.where(known.contains).length / c.pseudowords.length;
  var estimate = 0.0;
  if (f < 1) {
    for (final band in c.bands) {
      final h = band.where(known.contains).length / band.length;
      estimate += c.bandSize * math.max(0, (h - f) / (1 - f));
    }
  }
  var stage = c.stageByVocab.first.stage;
  for (final s in c.stageByVocab) {
    if (estimate >= s.min) stage = s.stage;
  }
  return VocabularyResult(estimate: estimate, falseAlarmRate: f, reliable: f <= c.maxFalseAlarmRate, stage: stage);
}
