final _speaker = RegExp(r'^\s*[A-Z][A-Za-z]*(?: [A-Z][A-Za-z.]*)?:\s+');
final _sentenceEnd = RegExp(r'(?<=[.!?])\s+');
final _letter = RegExp(r'[A-Za-z0-9]');

/// يقسم نصاً صوتياً إلى جمل قصيرة للمحاكاة، بلا أسماء المتكلمين.
List<String> transcriptSegments(String transcript) => [
      for (final line in transcript.split('\n'))
        for (final s in line.replaceFirst(_speaker, '').split(_sentenceEnd))
          if (s.trim().isNotEmpty) s.trim(),
    ];

/// موضع عبارة مبرزة في النص.
class TextRange {
  const TextRange(this.start, this.end);
  final int start;
  final int end;
}

/// مواضع العبارات المستهدفة في النص، لإبرازها. يُطابق الجزء الثابت قبل "..."
/// بلا علامة الترقيم الأخيرة، دون اعتبار لحالة الأحرف، وككلمات كاملة.
List<TextRange> highlightRanges(String text, Iterable<String> chunkTexts) {
  final lower = text.toLowerCase();
  final found = <TextRange>[];
  for (final chunk in chunkTexts) {
    final needle = _core(chunk).toLowerCase();
    if (needle.isEmpty) continue;
    var from = 0;
    while (true) {
      final i = lower.indexOf(needle, from);
      if (i < 0) break;
      final end = i + needle.length;
      final okStart = i == 0 || !_letter.hasMatch(text[i - 1]);
      final okEnd = end == text.length || !_letter.hasMatch(text[end]);
      if (okStart && okEnd) found.add(TextRange(i, end));
      from = i + 1;
    }
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  final merged = <TextRange>[];
  for (final r in found) {
    if (merged.isNotEmpty && r.start <= merged.last.end) {
      final last = merged.removeLast();
      merged.add(TextRange(last.start, r.end > last.end ? r.end : last.end));
    } else {
      merged.add(r);
    }
  }
  return merged;
}

String _core(String chunk) {
  final cut = chunk.split(RegExp(r'\.\.\.|…')).first.trim();
  return cut.replaceFirst(RegExp(r'[.!?,]+$'), '');
}

/// وقت الخطوة كما يُعرض: 06:12، أو +00:12 بعد تجاوز الوقت المقترح.
String formatClock(int seconds) {
  final s = seconds.abs();
  String two(int n) => n.toString().padLeft(2, '0');
  final text = '${two(s ~/ Duration.secondsPerMinute)}:${two(s % Duration.secondsPerMinute)}';
  return seconds < 0 ? '+$text' : text;
}
