import 'rules.dart';
import 'step_type.dart';
import 'text_match.dart';

/// نتيجة فحص ملف محتوى. الأخطاء تمنع تحميل الملف، والتحذيرات للعلم فقط.
class ValidationReport {
  final List<String> errors = [];
  final List<String> warnings = [];
  bool get isValid => errors.isEmpty;
}

final _arabic = RegExp(r'[؀-ۿ]');
final _latin = RegExp(r'[A-Za-z]');

/// يفحص ملف وحدة واحدة مقابل قواعد المحتوى.
ValidationReport validateUnit(Map<String, dynamic> json, ContentRules rules) {
  final v = _Checker();
  final ids = <String>{};
  void id(Map<String, dynamic> m, String path) {
    final value = v.str(m, 'id', path);
    if (value != null && !ids.add(value)) v.error('$path.id', 'معرّف مكرر "$value"');
  }

  v.schema(json, rules);
  id(json, 'unit');
  v.str(json, 'stageId', 'unit');
  v.positiveInt(json, 'order', 'unit');
  v.str(json, 'topic_ar', 'unit', arabic: true);
  v.strings(json, 'goals_ar', 'unit', arabic: true);

  // الأنماط
  final patterns = v.list(json, 'patterns', 'unit');
  final patternIds = {for (final p in patterns) if (p is Map && p['id'] is String) p['id'] as String};
  v.count(patterns.length, rules.patternsPerUnit, rules.patternsPerUnit, 'unit.patterns');
  for (final (i, p) in patterns.indexed) {
    final path = 'patterns[$i]';
    final m = v.obj(p, path);
    if (m == null) continue;
    id(m, path);
    v.str(m, 'name_ar', path, arabic: true);
    v.str(m, 'formula', path, english: true);
    v.str(m, 'explanation_ar', path, arabic: true);
    v.strings(m, 'examples', path, english: true);
  }

  // العبارات
  final chunks = v.list(json, 'chunks', 'unit');
  v.count(chunks.length, rules.chunksPerUnitMin, rules.chunksPerUnitMax, 'unit.chunks');
  final chunkText = <String, String>{};
  for (final (i, c) in chunks.indexed) {
    final path = 'chunks[$i]';
    final m = v.obj(c, path);
    if (m == null) continue;
    id(m, path);
    final text = v.str(m, 'text_en', path, english: true);
    if (text != null && m['id'] is String) chunkText[m['id'] as String] = text;
    v.str(m, 'meaning_ar', path, arabic: true);
    v.oneOf(m, 'function', rules.chunkFunctions, path);
    v.oneOf(m, 'cefr', rules.cefrLevels, path);
    v.positiveInt(m, 'freqBand', path);
    v.str(m, 'audio', path);
    v.strings(m, 'examples', path, english: true);
  }

  // النصوص الصوتية: كل عبارة مستهدفة يجب أن تظهر فعلاً في النص.
  final texts = v.list(json, 'inputTexts', 'unit');
  v.count(texts.length, rules.inputTextsPerUnit, rules.inputTextsPerUnit, 'unit.inputTexts');
  final textIds = <String>{};
  for (final (i, t) in texts.indexed) {
    final path = 'inputTexts[$i]';
    final m = v.obj(t, path);
    if (m == null) continue;
    id(m, path);
    if (m['id'] is String) textIds.add(m['id'] as String);
    v.str(m, 'title_ar', path, arabic: true);
    v.str(m, 'audio', path);
    v.positiveInt(m, 'durationSec', path);
    final transcript = v.str(m, 'transcript', path, english: true);
    for (final ref in v.refs(m, 'targetChunkIds', chunkText.keys.toSet(), path)) {
      if (transcript != null && !textContainsChunk(transcript, chunkText[ref]!)) {
        v.error('$path.targetChunkIds', 'العبارة "${chunkText[ref]}" غير موجودة في النص');
      }
    }
    // أسئلة الفهم: خياران على الأقل، والإجابة رقم خيار موجود.
    final qs = m['questions'] is List ? m['questions'] as List : const <dynamic>[];
    for (final (k, q) in qs.indexed) {
      final qp = '$path.questions[$k]';
      final qm = v.obj(q, qp);
      if (qm == null) continue;
      v.str(qm, 'q', qp);
      final opts = qm['options'];
      if (opts is! List || opts.length < 2) v.error('$qp.options', 'خياران على الأقل');
      final a = qm['answer'];
      if (a is! int || opts is! List || a < 0 || a >= opts.length) v.error('$qp.answer', 'رقم الإجابة خارج الخيارات');
    }
  }

  // السيناريوهات
  final scenarios = v.list(json, 'scenarios', 'unit');
  v.count(scenarios.length, rules.scenariosPerUnit, rules.scenariosPerUnit, 'unit.scenarios');
  final scenarioIds = <String>{};
  for (final (i, s) in scenarios.indexed) {
    final path = 'scenarios[$i]';
    final m = v.obj(s, path);
    if (m == null) continue;
    id(m, path);
    if (m['id'] is String) scenarioIds.add(m['id'] as String);
    v.str(m, 'persona', path, english: true);
    v.str(m, 'setting_ar', path, arabic: true);
    v.str(m, 'learnerGoal_ar', path, arabic: true);
    v.refs(m, 'targetChunkIds', chunkText.keys.toSet(), path);
    v.positiveInt(m, 'maxTurns', path);
  }

  // المهمة الختامية
  final task = v.obj(json['finalTask'], 'finalTask');
  String? taskId;
  if (task != null) {
    id(task, 'finalTask');
    taskId = task['id'] is String ? task['id'] as String : null;
    _validateTask(v, task, 'final', rules, 'finalTask');
  }

  // الجلسات: الترتيب 1..n، ومستوى بلوم يصعد مع الترتيب، والمدة ثابتة.
  final lessons = v.list(json, 'lessons', 'unit');
  v.count(lessons.length, rules.lessonsPerUnit, rules.lessonsPerUnit, 'unit.lessons');
  for (final (i, l) in lessons.indexed) {
    final path = 'lessons[$i]';
    final m = v.obj(l, path);
    if (m == null) continue;
    id(m, path);
    v.str(m, 'title_ar', path, arabic: true);
    if (m['order'] != i + 1) v.error('$path.order', 'الترتيب يجب أن يكون ${i + 1}');
    if (m['bloomLevel'] != i + 1) {
      v.error('$path.bloomLevel', 'مستوى بلوم يجب أن يصعد مع ترتيب الجلسة (${i + 1})');
    }
    var minutes = 0;
    for (final (j, s) in v.list(m, 'steps', path).indexed) {
      final sp = '$path.steps[$j]';
      final step = v.obj(s, sp);
      if (step == null) continue;
      minutes += v.positiveInt(step, 'minutes', sp) ?? 0;
      final typeKey = step['type'];
      final type = typeKey is String ? StepType.tryParse(typeKey) : null;
      if (type == null) {
        v.error('$sp.type', 'نوع خطوة غير معروف "$typeKey"');
        continue;
      }
      switch (type) {
        case StepType.comprehensibleInput || StepType.shadowing:
          v.ref(step, 'ref', textIds, sp);
        case StepType.freeConversation:
          v.ref(step, 'ref', scenarioIds, sp);
        case StepType.finalTask:
          v.ref(step, 'ref', {?taskId}, sp);
        case StepType.noticing:
          final refs = v.refs(step, 'refs', chunkText.keys.toSet(), sp);
          v.count(refs.length, rules.chunksPerNoticing, rules.chunksPerNoticing, '$sp.refs');
        case StepType.guidedProduction:
          v.strings(step, 'prompts', sp, english: true);
        case StepType.fluency432:
          v.str(step, 'prompt', sp, english: true);
        case StepType.grammar:
          v.ref(step, 'ref', patternIds, sp);
        case StepType.srsWarmup || StepType.reflection:
          break;
      }
    }
    if (minutes != rules.lessonMinutes) {
      v.error('$path.steps', 'مجموع المدد $minutes دقيقة والمطلوب ${rules.lessonMinutes}');
    }
  }
  return v.report;
}

/// يفحص ملف المرحلة: الوحدات الثماني وواصفات القدرة ومهمة البوابة.
ValidationReport validateStage(Map<String, dynamic> json, ContentRules rules) {
  final v = _Checker();
  v.schema(json, rules);
  v.str(json, 'id', 'stage');
  v.oneOf(json, 'code', rules.stageCodes, 'stage');
  v.str(json, 'title_ar', 'stage', arabic: true);
  final min = json['levelMin'];
  final max = json['levelMax'];
  if (min is! num || max is! num || min >= max) {
    v.error('stage.levelMin', 'levelMin و levelMax رقمان و levelMin أصغر');
  }

  final units = v.list(json, 'units', 'stage');
  v.count(units.length, rules.unitsPerStage, rules.unitsPerStage, 'stage.units');
  for (final (i, u) in units.indexed) {
    final path = 'units[$i]';
    final m = v.obj(u, path);
    if (m == null) continue;
    v.str(m, 'id', path);
    v.str(m, 'topic_ar', path, arabic: true);
    if (m['order'] != i + 1) v.error('$path.order', 'الترتيب يجب أن يكون ${i + 1}');
    if (m['file'] == null) {
      v.report.warnings.add('$path: وحدة "${m['topic_ar']}" لم تُكتب بعد');
    } else {
      v.str(m, 'file', path);
    }
  }

  final canDos = v.list(json, 'canDos', 'stage');
  v.count(canDos.length, rules.canDosPerStageMin, rules.canDosPerStageMax, 'stage.canDos');
  for (final (i, c) in canDos.indexed) {
    final path = 'canDos[$i]';
    final m = v.obj(c, path);
    if (m == null) continue;
    v.str(m, 'id', path);
    final text = v.str(m, 'text_ar', path, arabic: true);
    if (text != null && !text.startsWith('أستطيع')) {
      v.error('$path.text_ar', 'واصف القدرة يبدأ بـ "أستطيع"');
    }
    v.strings(m, 'linkedTaskIds', path);
  }

  final gate = v.obj(json['gateTask'], 'gateTask');
  if (gate != null) {
    v.str(gate, 'id', 'gateTask');
    _validateTask(v, gate, 'gate', rules, 'gateTask');
  }
  return v.report;
}

void _validateTask(_Checker v, Map<String, dynamic> m, String type, ContentRules rules, String path) {
  if (m['type'] != type) v.error('$path.type', 'النوع يجب أن يكون "$type"');
  v.str(m, 'prompt_ar', path, arabic: true);
  v.str(m, 'prompt_en', path, english: true);
  v.positiveInt(m, 'timeLimitSec', path);
  final rubric = v.obj(m['rubric'], '$path.rubric');
  if (rubric == null) return;
  v.str(rubric, 'id', '$path.rubric');
  final criteria = v.list(rubric, 'criteria', '$path.rubric');
  if (criteria.isEmpty) v.error('$path.rubric.criteria', 'معيار واحد على الأقل');
  for (final (i, c) in criteria.indexed) {
    final cp = '$path.rubric.criteria[$i]';
    final cm = v.obj(c, cp);
    if (cm == null) continue;
    v.str(cm, 'name_ar', cp, arabic: true);
    final levels = v.obj(cm['levels'], '$cp.levels');
    if (levels == null) continue;
    for (final score in rules.rubricScores) {
      v.str(levels, '$score', '$cp.levels', arabic: true);
    }
  }
}

/// أدوات الفحص: كل دالة تسجّل الخطأ بمساره وتكمل، حتى يرى كاتب المحتوى كل
/// الأخطاء مرة واحدة.
class _Checker {
  final report = ValidationReport();

  void error(String path, String msg) => report.errors.add('$path: $msg');

  void schema(Map<String, dynamic> m, ContentRules rules) {
    if (m['schemaVersion'] != rules.schemaVersion) {
      error('schemaVersion', 'إصدار المخطط يجب أن يكون ${rules.schemaVersion}');
    }
  }

  Map<String, dynamic>? obj(Object? value, String path) {
    if (value is Map<String, dynamic>) return value;
    error(path, 'يجب أن يكون كائناً');
    return null;
  }

  List<dynamic> list(Map<String, dynamic> m, String k, String path) {
    final value = m[k];
    if (value is List) return value;
    error('$path.$k', 'يجب أن يكون قائمة');
    return const [];
  }

  String? str(Map<String, dynamic> m, String k, String path,
      {bool arabic = false, bool english = false}) {
    final value = m[k];
    if (value is! String || value.trim().isEmpty) {
      error('$path.$k', 'نص مطلوب');
      return null;
    }
    if (arabic && !_arabic.hasMatch(value)) error('$path.$k', 'يجب أن يكون بالعربية');
    if (english && !_latin.hasMatch(value)) error('$path.$k', 'يجب أن يكون بالإنجليزية');
    return value;
  }

  void strings(Map<String, dynamic> m, String k, String path,
      {bool arabic = false, bool english = false}) {
    final items = list(m, k, path);
    if (items.isEmpty) error('$path.$k', 'قائمة فارغة');
    for (var i = 0; i < items.length; i++) {
      str({'v': items[i]}, 'v', '$path.$k[$i]', arabic: arabic, english: english);
    }
  }

  int? positiveInt(Map<String, dynamic> m, String k, String path) {
    final value = m[k];
    if (value is int && value > 0) return value;
    error('$path.$k', 'عدد صحيح موجب مطلوب');
    return null;
  }

  void oneOf(Map<String, dynamic> m, String k, Set<String> allowed, String path) {
    final value = m[k];
    if (!allowed.contains(value)) error('$path.$k', 'القيمة "$value" غير مسموحة');
  }

  void count(int n, int min, int max, String path) {
    if (n < min || n > max) {
      error(path, min == max ? 'العدد $n والمطلوب $min' : 'العدد $n والمطلوب من $min إلى $max');
    }
  }

  void ref(Map<String, dynamic> m, String k, Set<String> known, String path) {
    final value = m[k];
    if (value is! String || !known.contains(value)) {
      error('$path.$k', 'مرجع غير موجود "$value"');
    }
  }

  /// يعيد المراجع الصحيحة فقط.
  List<String> refs(Map<String, dynamic> m, String k, Set<String> known, String path) {
    final valid = <String>[];
    for (final value in list(m, k, path)) {
      if (value is String && known.contains(value)) {
        valid.add(value);
      } else {
        error('$path.$k', 'مرجع غير موجود "$value"');
      }
    }
    return valid;
  }
}
