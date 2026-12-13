import 'package:session_engine/session_engine.dart';

/// نسختا المقطع: بسرعة المرحلة، و«ببطء» بسرعتها البطيئة.
typedef ClipFiles = ({String normal, String slow});

/// حزمة صوت مرحلة واحدة، تُنزَّل كاملة عند اختيار المرحلة.
/// version تتغير كلما أُعيد توليد صوت المرحلة، فتُعرف الحزمة القديمة.
typedef AudioPack = ({String stageId, int files, int bytes, String version});

/// فهرس المقاطع المولَّدة مسبقاً (assets/audio/manifest.json): نص → ملفان.
class SpeechManifest {
  const SpeechManifest({required this.engine, required this.items, this.measuredWpm = const {}, this.packs = const {}});
  static const empty = SpeechManifest(engine: 'none', items: {});

  final String engine;

  /// مسارات نسبية داخل assets/audio/.
  final Map<String, ClipFiles> items;

  /// حزم المراحل بمعرّف المرحلة (pre_a1، a1، ...).
  final Map<String, AudioPack> packs;

  /// السرعة المقيسة بعد التوليد (كلمة في الدقيقة) للمقاطع الطويلة بما يكفي للقياس.
  final Map<String, ({String stage, double normal, double slow})> measuredWpm;

  factory SpeechManifest.fromJson(Map<String, dynamic> j) {
    final items = j['items'];
    if (j['engine'] is! String || items is! Map<String, dynamic>) {
      throw const FormatException('فهرس الصوت: engine أو items مفقود');
    }
    final measured = j['measuredWpm'] as Map<String, dynamic>? ?? const {};
    final packs = j['packs'] as Map<String, dynamic>? ?? const {};
    return SpeechManifest(
      engine: j['engine'] as String,
      items: {
        for (final e in items.entries)
          e.key: (normal: (e.value as Map)['normal'] as String, slow: (e.value as Map)['slow'] as String),
      },
      packs: {
        for (final e in packs.entries)
          e.key: (
            stageId: e.key,
            files: (e.value as Map)['files'] as int,
            bytes: (e.value as Map)['bytes'] as int,
            version: (e.value as Map)['version'] as String,
          ),
      },
      measuredWpm: {
        for (final e in measured.entries)
          e.key: (
            stage: (e.value as Map)['stage'] as String,
            normal: ((e.value as Map)['normal'] as num).toDouble(),
            slow: ((e.value as Map)['slow'] as num).toDouble(),
          ),
      },
    );
  }

  /// ملفات وحدة واحدة: العادية أولاً لأنها تُشغَّل أكثر، ثم البطيئة.
  List<String> filesOfUnit(String unitId) {
    final prefix = '$unitId/';
    final normal = <String>{}, slow = <String>{};
    for (final c in items.values) {
      if (c.normal.startsWith(prefix)) normal.add(c.normal);
      if (c.slow.startsWith(prefix)) slow.add(c.slow);
    }
    return [...normal, ...slow];
  }

  ClipFiles? clipsFor(String text, {String? speaker}) =>
      (speaker == null ? null : items[speechKey(text, speaker: speaker)]) ?? items[speechKey(text)];

  /// الملف الجاهز لهذا النص، أو null فيُقرأ بصوت الجهاز.
  String? fileFor(String text, {String? speaker, bool slow = false}) {
    final c = clipsFor(text, speaker: speaker);
    return c == null ? null : (slow ? c.slow : c.normal);
  }
}
