final _nonWord = RegExp(r"[^\p{L}\p{N}']+", unicode: true);
final _ellipsis = RegExp(r'\.\.\.|…');

/// توحيد نص للمقارنة: حروف صغيرة، وفاصلة علوية واحدة، وكل ما ليس حرفاً أو
/// رقماً يصبح مسافة واحدة.
String normalizeForMatch(String s) =>
    s.toLowerCase().replaceAll('’', "'").replaceAll(_nonWord, ' ').trim();

/// الجزء الثابت من العبارة قبل الفراغ "..." (مثل: "My name is ..." ← "my name is").
String chunkCore(String chunkText) {
  final m = _ellipsis.firstMatch(chunkText);
  return normalizeForMatch(m == null ? chunkText : chunkText.substring(0, m.start));
}

/// هل يظهر الجزء الثابت من العبارة في النص ككلمات كاملة؟
bool textContainsChunk(String text, String chunkText) {
  final core = chunkCore(chunkText);
  if (core.isEmpty) return false;
  return ' ${normalizeForMatch(text)} '.contains(' $core ');
}

/// الكلمات الفريدة في النص بعد التوحيد؛ تُشتق من النص بدل حفظها في الملف.
Set<String> wordSet(String text) {
  final n = normalizeForMatch(text);
  return n.isEmpty ? <String>{} : n.split(' ').toSet();
}
