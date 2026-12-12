import 'fluency.dart';

/// حال كلمة من النص الأصلي بعد مقارنته بما سُمع.
enum WordStatus {
  /// وصلت واضحة.
  matched,

  /// سُمعت كلمة أخرى مكانها.
  substituted,

  /// لم تُسمع.
  missing,
}

class AlignedWord {
  const AlignedWord({required this.reference, required this.status, this.heard});

  /// الكلمة كما في النص الأصلي، بعلامات ترقيمها، للعرض.
  final String reference;
  final WordStatus status;

  /// ما سُمع مكانها، إن كانت مستبدلة.
  final String? heard;
}

class AlignmentResult {
  const AlignmentResult({required this.words, required this.extra});

  /// كلمات النص الأصلي بالترتيب، مع حال كل منها.
  final List<AlignedWord> words;

  /// كلمات سُمعت وليست في النص (لا تُنقص الوضوح).
  final List<String> extra;

  int get referenceCount => words.length;
  int get matchedCount => words.where((w) => w.status == WordStatus.matched).length;

  /// الوضوح = الكلمات المتطابقة ÷ كلمات الأصل × 100 (الخوارزمية 2، البند 7).
  double get clarityPct => referenceCount == 0 ? 0 : 100 * matchedCount / referenceCount;
}

List<String> _tokens(String text) => [
      for (final t in text.split(RegExp(r'\s+')))
        if (normalizeToken(t).isNotEmpty) t.trim(),
    ];

/// محاذاة كلمات ما سُمع مع كلمات النص الأصلي بمسافة ليفنشتاين على مستوى
/// الكلمات، دون اعتبار لحالة الأحرف وعلامات الترقيم.
AlignmentResult alignWords(String reference, String heard) {
  final ref = _tokens(reference);
  final hyp = _tokens(heard);
  final r = [for (final t in ref) normalizeToken(t)];
  final h = [for (final t in hyp) normalizeToken(t)];

  // d[i][j] = أقل كلفة لتحويل أول i من الأصل إلى أول j مما سُمع.
  final d = List.generate(r.length + 1, (i) => List<int>.filled(h.length + 1, 0));
  for (var i = 0; i <= r.length; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= h.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= r.length; i++) {
    for (var j = 1; j <= h.length; j++) {
      final sub = d[i - 1][j - 1] + (r[i - 1] == h[j - 1] ? 0 : 1);
      final del = d[i - 1][j] + 1;
      final ins = d[i][j - 1] + 1;
      d[i][j] = sub < del ? (sub < ins ? sub : ins) : (del < ins ? del : ins);
    }
  }

  // الرجوع من النهاية: نفضّل التطابق والاستبدال، ثم الحذف، ثم الإضافة.
  final words = <AlignedWord>[];
  final extra = <String>[];
  var i = r.length;
  var j = h.length;
  while (i > 0 || j > 0) {
    final subOk = i > 0 && j > 0 && d[i][j] == d[i - 1][j - 1] + (r[i - 1] == h[j - 1] ? 0 : 1);
    final delOk = i > 0 && d[i][j] == d[i - 1][j] + 1;
    // عند التعادل: الكلمة المسموعة تُنسب إلى أقرب كلمة أصلية إليها في الحروف
    // ("life" إلى "live" لا إلى "in")، والأخرى تُعدّ مفقودة.
    final preferDelete = subOk &&
        delOk &&
        r[i - 1] != h[j - 1] &&
        i >= 2 &&
        _similarity(r[i - 2], h[j - 1]) > _similarity(r[i - 1], h[j - 1]);
    if (subOk && !preferDelete) {
      final same = r[i - 1] == h[j - 1];
      words.add(AlignedWord(
        reference: ref[i - 1],
        status: same ? WordStatus.matched : WordStatus.substituted,
        heard: same ? null : hyp[j - 1],
      ));
      i--;
      j--;
    } else if (delOk) {
      words.add(AlignedWord(reference: ref[i - 1], status: WordStatus.missing));
      i--;
    } else {
      extra.add(hyp[j - 1]);
      j--;
    }
  }
  return AlignmentResult(words: words.reversed.toList(), extra: extra.reversed.toList());
}

/// تشابه كلمتين في الحروف: 1 متطابقتان، 0 لا شيء مشترك.
double _similarity(String a, String b) {
  if (a.isEmpty && b.isEmpty) return 1;
  final d = List.generate(a.length + 1, (i) => List<int>.filled(b.length + 1, 0));
  for (var i = 0; i <= a.length; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= b.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final c = a[i - 1] == b[j - 1] ? 0 : 1;
      d[i][j] = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + c].reduce((x, y) => x < y ? x : y);
    }
  }
  final longest = a.length > b.length ? a.length : b.length;
  return 1 - d[a.length][b.length] / longest;
}

/// نسبة كلمات العبارة (جزؤها الثابت قبل "...") التي ظهرت فيما قاله المتعلم.
double matchRatio(String chunkText, String heard) {
  final core = chunkText.split(RegExp(r'\.\.\.|…')).first;
  final a = alignWords(core, heard);
  return a.referenceCount == 0 ? 0 : a.matchedCount / a.referenceCount;
}
