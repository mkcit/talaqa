import 'dart:convert';

import 'dimension.dart';

/// عنصر يُرسل إلى المقيّم (Claude) في الوضع اليدوي.
class EvalItem {
  const EvalItem({
    required this.itemId,
    required this.stageCode,
    required this.taskPrompt,
    required this.targetChunks,
    required this.transcript,
    required this.rubric,
    this.durationSec,
  });

  final String itemId;
  final String stageCode;
  final String taskPrompt;
  final List<String> targetChunks;
  final String transcript;
  final String rubric;

  /// مدة الكلام بالثواني، لحساب حركات التفاعل في 5 دقائق.
  final double? durationSec;
}

/// مخطط مخرجات المقيّم كما في الوثيقة، يُدرج في نص التعليمات.
const evaluatorSchemaExample = '''{
  "itemId": "",
  "wordCount": 0,
  "clauseCount": 0,
  "errorFreeClauses": 0,
  "asUnits": 0,
  "interactionMoves": 0,
  "discourseMarkers": [""],
  "errors": [
    {
      "type": "grammar | vocabulary | collocation | word_order | missing_word",
      "original": "",
      "correction": "",
      "explanation_ar": "",
      "severity": "minor | major",
      "asrSuspect": false
    }
  ],
  "dimensionEstimates": {
    "fluency":     { "score": 0.0, "reason_ar": "" },
    "accuracy":    { "score": 0.0, "reason_ar": "" },
    "range":       { "score": 0.0, "reason_ar": "" },
    "interaction": { "score": 0.0, "reason_ar": "" },
    "coherence":   { "score": 0.0, "reason_ar": "" }
  },
  "rubricScores": [{ "criterion": "", "score": 1 }],
  "targetChunksUsed": [""],
  "feedback_ar": {
    "strengths": ["", "", ""],
    "topErrors": [0, 1, 2],
    "suggestedChunk": { "en": "", "ar": "" }
  }
}''';

/// يبني نص التعليمات الكامل لكل العناصر دفعة واحدة (التجميع اليومي).
String buildEvaluatorPrompt(String template, List<EvalItem> items) {
  if (items.isEmpty) throw ArgumentError('لا عناصر للتقييم');
  final b = StringBuffer();
  for (final (i, it) in items.indexed) {
    b
      ..writeln('--- العنصر ${i + 1} ---')
      ..writeln('itemId: ${it.itemId}')
      ..writeln('المستوى: ${it.stageCode}')
      ..writeln('المهمة: ${it.taskPrompt}')
      ..writeln('العبارات المستهدفة: ${it.targetChunks.isEmpty ? '-' : it.targetChunks.join(' | ')}')
      ..writeln('المعيار: ${it.rubric}')
      ..writeln('نص المتعلم:')
      ..writeln(it.transcript.trim())
      ..writeln();
  }
  return template.replaceAll('{schema}', evaluatorSchemaExample).replaceAll('{items}', b.toString().trimRight());
}

enum EvalErrorType {
  grammar,
  vocabulary,
  collocation,
  wordOrder('word_order'),
  missingWord('missing_word');

  const EvalErrorType([this._key]);
  final String? _key;
  String get key => _key ?? name;

  static EvalErrorType? tryParse(Object? v) {
    for (final t in values) {
      if (t.key == v) return t;
    }
    return null;
  }
}

class EvalError {
  const EvalError({
    required this.type,
    required this.original,
    required this.correction,
    required this.explanationAr,
    required this.major,
    required this.asrSuspect,
  });
  final EvalErrorType type;
  final String original;
  final String correction;
  final String explanationAr;
  final bool major;
  final bool asrSuspect;
}

class DimensionEstimate {
  const DimensionEstimate(this.score, this.reasonAr);
  final double score;
  final String reasonAr;
}

/// نتيجة مقيّم واحدة بعد التحقق.
class EvaluatorResult {
  const EvaluatorResult({
    required this.itemId,
    required this.wordCount,
    required this.clauseCount,
    required this.errorFreeClauses,
    required this.asUnits,
    required this.interactionMoves,
    required this.discourseMarkers,
    required this.errors,
    required this.dimensions,
    required this.rubricScores,
    required this.targetChunksUsed,
    required this.strengths,
    required this.topErrors,
    required this.suggestedEn,
    required this.suggestedAr,
    required this.raw,
  });

  final String itemId;
  final int wordCount;
  final int clauseCount;
  final int errorFreeClauses;
  final int asUnits;
  final int interactionMoves;
  final List<String> discourseMarkers;
  final List<EvalError> errors;
  final Map<Dimension, DimensionEstimate> dimensions;
  final Map<String, int> rubricScores;
  final List<String> targetChunksUsed;
  final List<String> strengths;

  /// أهم الأخطاء (مواضع في [errors]).
  final List<int> topErrors;
  final String? suggestedEn;
  final String? suggestedAr;

  /// العنصر كما لُصق، يُحفظ كما هو.
  final Map<String, dynamic> raw;

  /// الأخطاء اللغوية الحقيقية: بلا ما يُشتبه أنه خطأ تحويل آلي.
  List<EvalError> get countedErrors => [for (final e in errors) if (!e.asrSuspect) e];

  List<EvalError> get topErrorList => [for (final i in topErrors) errors[i]];
}

/// نتيجة قراءة ما لصقه المتعلم.
class EvalParse {
  const EvalParse(this.results, this.problems);
  final List<EvaluatorResult> results;

  /// أسباب الرفض بالعربية؛ فارغة إن صحّ كل شيء.
  final List<String> problems;
  bool get ok => problems.isEmpty && results.isNotEmpty;
}

/// الأبعاد التي يقدّرها المقيّم (النطق يُقاس محلياً فقط).
const evaluatedDimensions = [
  Dimension.fluency,
  Dimension.accuracy,
  Dimension.range,
  Dimension.interaction,
  Dimension.coherence,
];

/// يستخرج JSON من نص ملصوق: داخل كتلة كود أو من أول قوس إلى آخره.
String? extractJson(String pasted) {
  final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(pasted);
  final body = (fence?.group(1) ?? pasted).trim();
  final starts = [body.indexOf('['), body.indexOf('{')].where((i) => i >= 0);
  if (starts.isEmpty) return null;
  final start = starts.reduce((a, b) => a < b ? a : b);
  final end = body[start] == '[' ? body.lastIndexOf(']') : body.lastIndexOf('}');
  if (end <= start) return null;
  return body.substring(start, end + 1);
}

/// يقرأ ما لصقه المتعلم ويتحقق منه كاملاً. لا يقبل جزءاً ويرفض جزءاً: إن
/// فشل أي عنصر تُعرض كل الأسباب ليعيد المتعلم اللصق.
EvalParse parseEvaluatorOutput(String pasted) {
  final jsonText = extractJson(pasted);
  if (jsonText == null) {
    return const EvalParse([], ['لم أجد JSON في النص الملصوق. انسخ كتلة الكود كاملة من رد Claude.']);
  }
  Object? decoded;
  try {
    decoded = jsonDecode(jsonText);
  } on FormatException {
    return const EvalParse([], ['النص ليس JSON صالحاً، ربما نُسخ ناقصاً. انسخ كتلة الكود كاملة من رد Claude.']);
  }
  final list = decoded is List ? decoded : [decoded];
  final results = <EvaluatorResult>[];
  final problems = <String>[];
  final seen = <String>{};
  for (final (i, item) in list.indexed) {
    final where = list.length == 1 ? '' : 'العنصر ${i + 1}: ';
    if (item is! Map<String, dynamic>) {
      problems.add('$whereليس كائن JSON.');
      continue;
    }
    final p = <String>[];
    final r = _readResult(item, p);
    if (r != null && !seen.add(r.itemId)) p.add('itemId «${r.itemId}» مكرر');
    if (p.isEmpty && r != null) {
      results.add(r);
    } else {
      problems.addAll(p.map((m) => '$where$m'));
    }
  }
  return EvalParse(problems.isEmpty ? results : const [], problems);
}

EvaluatorResult? _readResult(Map<String, dynamic> j, List<String> p) {
  String? str(Map<String, dynamic> m, String k, String path, {bool required = true}) {
    final v = m[k];
    if (v is String && (v.trim().isNotEmpty || !required)) return v.trim();
    if (v == null && !required) return null;
    p.add('الحقل $path${k.isEmpty ? '' : k} مفقود أو ليس نصاً');
    return null;
  }

  int? count(String k) {
    final v = j[k];
    if (v is num && v >= 0 && v == v.roundToDouble()) return v.toInt();
    p.add('الحقل $k يجب أن يكون عدداً صحيحاً غير سالب');
    return null;
  }

  List<String>? strings(Map<String, dynamic> m, String k, String path) {
    final v = m[k];
    if (v is List && v.every((x) => x is String)) return [for (final x in v) (x as String).trim()]..removeWhere((x) => x.isEmpty);
    p.add('الحقل $path$k يجب أن يكون قائمة نصوص');
    return null;
  }

  final itemId = str(j, 'itemId', '');
  final words = count('wordCount');
  final clauses = count('clauseCount');
  final errorFree = count('errorFreeClauses');
  final asUnits = count('asUnits');
  final moves = count('interactionMoves');
  if (clauses != null && errorFree != null && errorFree > clauses) {
    p.add('errorFreeClauses ($errorFree) أكبر من clauseCount ($clauses)');
  }
  final markers = strings(j, 'discourseMarkers', '');

  final errors = <EvalError>[];
  final rawErrors = j['errors'];
  if (rawErrors is! List) {
    p.add('الحقل errors يجب أن يكون قائمة');
  } else {
    for (final (i, e) in rawErrors.indexed) {
      final at = 'errors[$i].';
      if (e is! Map<String, dynamic>) {
        p.add('errors[$i] ليس كائناً');
        continue;
      }
      final type = EvalErrorType.tryParse(e['type']);
      if (type == null) p.add('${at}type غير معروف: ${e['type']}');
      final sev = e['severity'];
      if (sev != 'minor' && sev != 'major') p.add('${at}severity يجب أن يكون minor أو major');
      final asr = e['asrSuspect'] ?? false;
      if (asr is! bool) p.add('${at}asrSuspect يجب أن يكون true أو false');
      final original = str(e, 'original', at);
      final correction = str(e, 'correction', at);
      final expl = str(e, 'explanation_ar', at);
      if (type != null && (sev == 'minor' || sev == 'major') && asr is bool && original != null && correction != null && expl != null) {
        errors.add(EvalError(
          type: type,
          original: original,
          correction: correction,
          explanationAr: expl,
          major: sev == 'major',
          asrSuspect: asr,
        ));
      }
    }
  }

  final dims = <Dimension, DimensionEstimate>{};
  final rawDims = j['dimensionEstimates'];
  if (rawDims is! Map<String, dynamic>) {
    p.add('الحقل dimensionEstimates مفقود');
  } else {
    for (final d in evaluatedDimensions) {
      final v = rawDims[d.key];
      final score = v is Map ? v['score'] : null;
      if (score is! num || score < 1 || score > 5) {
        p.add('درجة ${d.labelAr} (dimensionEstimates.${d.key}.score) يجب أن تكون بين 1.0 و5.0');
        continue;
      }
      final reason = (v as Map)['reason_ar'];
      dims[d] = DimensionEstimate(score.toDouble(), reason is String ? reason.trim() : '');
    }
  }

  final rubric = <String, int>{};
  final rawRubric = j['rubricScores'] ?? const [];
  if (rawRubric is! List) {
    p.add('الحقل rubricScores يجب أن يكون قائمة');
  } else {
    for (final (i, r) in rawRubric.indexed) {
      final c = r is Map ? r['criterion'] : null;
      final s = r is Map ? r['score'] : null;
      if (c is! String || c.trim().isEmpty || s is! num) {
        p.add('rubricScores[$i] يحتاج criterion نصاً وscore رقماً');
      } else {
        rubric[c.trim()] = s.round();
      }
    }
  }
  final used = j.containsKey('targetChunksUsed') ? strings(j, 'targetChunksUsed', '') : const <String>[];

  var strengths = const <String>[];
  var top = const <int>[];
  String? sugEn, sugAr;
  final fb = j['feedback_ar'];
  if (fb is! Map<String, dynamic>) {
    p.add('الحقل feedback_ar مفقود');
  } else {
    strengths = strings(fb, 'strengths', 'feedback_ar.') ?? const [];
    final t = fb['topErrors'] ?? const [];
    if (t is! List || t.any((x) => x is! int)) {
      p.add('feedback_ar.topErrors يجب أن يكون قائمة أرقام');
    } else {
      top = t.cast<int>();
      final bad = top.where((x) => x < 0 || x >= (rawErrors is List ? rawErrors.length : 0));
      if (bad.isNotEmpty) p.add('feedback_ar.topErrors يشير إلى خطأ غير موجود: ${bad.join('، ')}');
    }
    final s = fb['suggestedChunk'];
    if (s is Map) {
      sugEn = s['en'] is String && (s['en'] as String).trim().isNotEmpty ? (s['en'] as String).trim() : null;
      sugAr = s['ar'] is String && (s['ar'] as String).trim().isNotEmpty ? (s['ar'] as String).trim() : null;
    }
  }

  if (p.isNotEmpty || itemId == null) return null;
  return EvaluatorResult(
    itemId: itemId,
    wordCount: words!,
    clauseCount: clauses!,
    errorFreeClauses: errorFree!,
    asUnits: asUnits!,
    interactionMoves: moves!,
    discourseMarkers: markers!,
    errors: errors,
    dimensions: dims,
    rubricScores: rubric,
    targetChunksUsed: used ?? const [],
    strengths: strengths,
    topErrors: top,
    suggestedEn: sugEn,
    suggestedAr: sugAr,
    raw: j,
  );
}

/// المؤشرات المحسوبة من عدّ المقيّم. ما لا يمكن حسابه (قسمة على صفر أو مدة
/// مجهولة) لا يظهر، فلا يدخل القياس رقم بلا معنى.
Map<String, double> metricsFromEvaluation(EvaluatorResult r, {double? durationSec}) {
  final m = <String, double>{};
  if (r.wordCount > 0) {
    m['errorsPer100Words'] = r.countedErrors.length * 100 / r.wordCount;
    m['discourseMarkersPer200Words'] = r.discourseMarkers.length * 200 / r.wordCount;
  }
  if (r.clauseCount > 0) m['errorFreeClausePct'] = r.errorFreeClauses * 100 / r.clauseCount;
  if (r.asUnits > 0) m['meanAsUnitLength'] = r.wordCount / r.asUnits;
  if (durationSec != null && durationSec > 0) m['interactionMovesPer5Min'] = r.interactionMoves * 300 / durationSec;
  return m;
}

/// يطابق النتائج بالعناصر المنتظرة: ما لم يُنتظر، وما بقي بلا نتيجة.
({List<String> unknown, List<String> missing}) matchResults(List<EvaluatorResult> results, Iterable<String> expected) {
  final exp = expected.toSet();
  final got = results.map((r) => r.itemId).toSet();
  return (unknown: [for (final id in got) if (!exp.contains(id)) id], missing: [for (final id in exp) if (!got.contains(id)) id]);
}
