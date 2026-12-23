import 'package:curriculum/curriculum.dart';

import 'text.dart';

final _speakerLabel = RegExp(r'^\s*([A-Z][A-Za-z]*(?: [A-Z][A-Za-z.]*)?):\s+');

/// سطر يُنطق: النص ومن يقوله (فارغ للراوي).
class SpokenLine {
  const SpokenLine(this.text, {this.speaker});
  final String text;
  final String? speaker;

  @override
  bool operator ==(Object other) => other is SpokenLine && other.text == text && other.speaker == speaker;
  @override
  int get hashCode => Object.hash(text, speaker);
  @override
  String toString() => '${speaker ?? '-'}: $text';
}

/// جمل الحوار بأسماء متكلميها، بالترتيب نفسه الذي تعطيه [transcriptSegments].
List<SpokenLine> dialogueLines(String transcript) => [
      for (final line in transcript.split('\n'))
        for (final s in transcriptSegments(line))
          SpokenLine(s, speaker: _speakerLabel.firstMatch(line)?.group(1)),
    ];

/// مفتاح المقطع الصوتي الجاهز: النص بمسافات موحّدة، مسبوقاً بالمتكلم إن وُجد.
String speechKey(String text, {String? speaker}) {
  final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  return speaker == null ? t : '$speaker|$t';
}

/// مقطع يُولَّد مسبقاً: سطر واحد، أو نص كامل من عدة أسطر (يُشغَّل دفعة واحدة).
class SpeechItem {
  const SpeechItem({required this.key, required this.lines, required this.kind});
  final String key;
  final List<SpokenLine> lines;

  /// segment أو full_text أو chunk أو example أو prompt.
  final String kind;

  Map<String, Object?> toJson() => {
        'key': key,
        'kind': kind,
        'lines': [
          for (final l in lines) {'text': l.text, 'speaker': l.speaker},
        ],
      };
}

/// كل ما قد يقرؤه التطبيق من محتوى الوحدة، بلا تكرار. ما ليس هنا (جملك الشخصية
/// مثلاً) يُقرأ بصوت الجهاز.
List<SpeechItem> speechCatalog(Unit unit) {
  final items = <String, SpeechItem>{};
  void add(String key, List<SpokenLine> lines, String kind) => items.putIfAbsent(
        key,
        () => SpeechItem(key: key, lines: lines, kind: kind),
      );

  for (final t in unit.inputTexts) {
    final lines = dialogueLines(t.transcript);
    for (final l in lines) {
      add(speechKey(l.text, speaker: l.speaker), [l], 'segment');
    }
    add(speechKey(fullTextOf(t.transcript)), lines, 'full_text');
  }
  for (final c in unit.chunks) {
    add(speechKey(c.textEn), [SpokenLine(c.textEn)], 'chunk');
    for (final e in c.examples) {
      add(speechKey(e), [SpokenLine(e)], 'example');
    }
  }
  // أمثلة القاعدة في خطوة «افهم القاعدة».
  for (final p in unit.patterns) {
    for (final e in p.examples) {
      add(speechKey(e), [SpokenLine(e)], 'example');
    }
  }
  for (final l in unit.lessons) {
    for (final s in l.steps) {
      for (final p in s.prompts) {
        add(speechKey(p), [SpokenLine(p, speaker: 'Teacher')], 'prompt');
      }
    }
  }
  return items.values.toList();
}

/// النص الكامل كما يُرسل إلى «استمع للنص كاملاً».
String fullTextOf(String transcript) => transcriptSegments(transcript).join(' ');
