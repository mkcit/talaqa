import 'step_type.dart';
import 'text_match.dart';

// النماذج تفترض أن الملف مرّ من المدقّق، فلا تكرر الفحص هنا.

List<String> _strings(Object? v) => [for (final e in (v as List? ?? const [])) e as String];
List<T> _objects<T>(Object? v, T Function(Map<String, dynamic>) f) =>
    [for (final e in (v as List? ?? const [])) f(e as Map<String, dynamic>)];

/// العبارة الجاهزة: وحدة المحتوى الأساسية.
class Chunk {
  const Chunk({
    required this.id,
    required this.textEn,
    required this.meaningAr,
    required this.function,
    required this.cefr,
    required this.freqBand,
    required this.audio,
    required this.image,
    required this.examples,
  });

  factory Chunk.fromJson(Map<String, dynamic> j) => Chunk(
        id: j['id'] as String,
        textEn: j['text_en'] as String,
        meaningAr: j['meaning_ar'] as String,
        function: j['function'] as String,
        cefr: j['cefr'] as String,
        freqBand: j['freqBand'] as int,
        audio: j['audio'] as String,
        image: j['image'] as String?,
        examples: _strings(j['examples']),
      );

  final String id;
  final String textEn;
  final String meaningAr;
  final String function;
  final String cefr;
  final int freqBand;
  final String audio;
  final String? image;
  final List<String> examples;
}

class Pattern {
  const Pattern({
    required this.id,
    required this.nameAr,
    required this.formula,
    required this.explanationAr,
    required this.examples,
  });

  factory Pattern.fromJson(Map<String, dynamic> j) => Pattern(
        id: j['id'] as String,
        nameAr: j['name_ar'] as String,
        formula: j['formula'] as String,
        explanationAr: j['explanation_ar'] as String,
        examples: _strings(j['examples']),
      );

  final String id;
  final String nameAr;
  final String formula;
  final String explanationAr;
  final List<String> examples;
}

/// سؤال فهم بعد الاستماع: خيارات وإجابة واحدة صحيحة.
class ComprehensionQuestion {
  const ComprehensionQuestion({required this.question, required this.options, required this.answer});

  factory ComprehensionQuestion.fromJson(Map<String, dynamic> j) => ComprehensionQuestion(
        question: j['q'] as String,
        options: _strings(j['options']),
        answer: j['answer'] as int,
      );

  final String question;
  final List<String> options;

  /// رقم الخيار الصحيح من 0.
  final int answer;
}

/// عبارة من وحدة سابقة تعود في محادثة لاحقة (تدوير)، منسوخة بنصها حتى تبقى الوحدة مستقلة.
typedef RecycledChunk = ({String textEn, String meaningAr});

/// نص صوتي للمدخل المفهوم والمحاكاة.
class InputText {
  const InputText({
    required this.id,
    required this.titleAr,
    required this.audio,
    required this.durationSec,
    required this.transcript,
    required this.targetChunkIds,
    this.questions = const [],
    this.glossary = const [],
  });

  factory InputText.fromJson(Map<String, dynamic> j) => InputText(
        id: j['id'] as String,
        titleAr: j['title_ar'] as String,
        audio: j['audio'] as String,
        durationSec: j['durationSec'] as int,
        transcript: j['transcript'] as String,
        targetChunkIds: _strings(j['targetChunkIds']),
        questions: _objects(j['questions'], ComprehensionQuestion.fromJson),
        glossary: [
          for (final g in (j['glossary'] as List<dynamic>? ?? const []))
            (en: (g as Map)['en'] as String, ar: g['ar'] as String),
        ],
      );

  final String id;
  final String titleAr;
  final String audio;
  final int durationSec;
  final String transcript;
  final List<String> targetChunkIds;

  /// أسئلة الفهم بعد الاستماع.
  final List<ComprehensionQuestion> questions;

  /// كلمات في النص أعلى من مستواه وليست من عبارات الوحدة، بمعناها.
  final List<({String en, String ar})> glossary;

  /// قائمة كلمات النص تُشتق منه، فلا تُحفظ نسخة قد تختلف عنه.
  Set<String> get wordList => wordSet(transcript);
}

class Scenario {
  const Scenario({
    required this.id,
    required this.persona,
    required this.settingAr,
    required this.learnerGoalAr,
    required this.targetChunkIds,
    required this.maxTurns,
    this.recycled = const [],
  });

  factory Scenario.fromJson(Map<String, dynamic> j) => Scenario(
        id: j['id'] as String,
        persona: j['persona'] as String,
        settingAr: j['setting_ar'] as String,
        learnerGoalAr: j['learnerGoal_ar'] as String,
        targetChunkIds: _strings(j['targetChunkIds']),
        maxTurns: j['maxTurns'] as int,
        recycled: [
          for (final r in (j['recycled'] as List<dynamic>? ?? const []))
            (textEn: (r as Map)['text_en'] as String, meaningAr: r['meaning_ar'] as String),
        ],
      );

  final String id;
  final String persona;
  final String settingAr;
  final String learnerGoalAr;
  final List<String> targetChunkIds;
  final int maxTurns;

  /// عبارات من وحدات سابقة يُطلب استعمالها في المحادثة.
  final List<RecycledChunk> recycled;
}

class LessonStep {
  const LessonStep({
    required this.type,
    required this.minutes,
    this.ref,
    this.refs = const [],
    this.prompts = const [],
    this.prompt,
  });

  factory LessonStep.fromJson(Map<String, dynamic> j) => LessonStep(
        type: StepType.tryParse(j['type'] as String)!,
        minutes: j['minutes'] as int,
        ref: j['ref'] as String?,
        refs: _strings(j['refs']),
        prompts: _strings(j['prompts']),
        prompt: j['prompt'] as String?,
      );

  final StepType type;
  final int minutes;
  final String? ref;
  final List<String> refs;
  final List<String> prompts;
  final String? prompt;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.order,
    required this.bloomLevel,
    required this.titleAr,
    required this.steps,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        order: j['order'] as int,
        bloomLevel: j['bloomLevel'] as int,
        titleAr: j['title_ar'] as String,
        steps: _objects(j['steps'], LessonStep.fromJson),
      );

  final String id;
  final int order;
  final int bloomLevel;
  final String titleAr;
  final List<LessonStep> steps;

  int get totalMinutes => steps.fold(0, (sum, s) => sum + s.minutes);
}

class RubricCriterion {
  const RubricCriterion({required this.nameAr, required this.levels});

  factory RubricCriterion.fromJson(Map<String, dynamic> j) => RubricCriterion(
        nameAr: j['name_ar'] as String,
        levels: {
          for (final e in (j['levels'] as Map<String, dynamic>).entries)
            int.parse(e.key): e.value as String,
        },
      );

  final String nameAr;

  /// وصف كل درجة (1 إلى 4).
  final Map<int, String> levels;
}

class Rubric {
  const Rubric({required this.id, required this.criteria});

  factory Rubric.fromJson(Map<String, dynamic> j) =>
      Rubric(id: j['id'] as String, criteria: _objects(j['criteria'], RubricCriterion.fromJson));

  final String id;
  final List<RubricCriterion> criteria;
}

/// مهمة حقيقية: ختامية لوحدة، أو بوابة مرحلة، أو تحديد مستوى.
class Task {
  const Task({
    required this.id,
    required this.type,
    required this.promptAr,
    required this.promptEn,
    required this.timeLimitSec,
    required this.rubric,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        type: j['type'] as String,
        promptAr: j['prompt_ar'] as String,
        promptEn: j['prompt_en'] as String,
        timeLimitSec: j['timeLimitSec'] as int,
        rubric: Rubric.fromJson(j['rubric'] as Map<String, dynamic>),
      );

  final String id;
  final String type;
  final String promptAr;
  final String promptEn;
  final int timeLimitSec;
  final Rubric rubric;
}

class Unit {
  const Unit({
    required this.id,
    required this.stageId,
    required this.order,
    required this.topicAr,
    required this.goalsAr,
    required this.patterns,
    required this.chunks,
    required this.inputTexts,
    required this.scenarios,
    required this.lessons,
    required this.finalTask,
    this.noteAr,
  });

  factory Unit.fromJson(Map<String, dynamic> j) => Unit(
        id: j['id'] as String,
        stageId: j['stageId'] as String,
        order: j['order'] as int,
        topicAr: j['topic_ar'] as String,
        goalsAr: _strings(j['goals_ar']),
        patterns: _objects(j['patterns'], Pattern.fromJson),
        chunks: _objects(j['chunks'], Chunk.fromJson),
        inputTexts: _objects(j['inputTexts'], InputText.fromJson),
        scenarios: _objects(j['scenarios'], Scenario.fromJson),
        lessons: _objects(j['lessons'], Lesson.fromJson),
        finalTask: Task.fromJson(j['finalTask'] as Map<String, dynamic>),
        noteAr: j['note_ar'] as String?,
      );

  final String id;
  final String stageId;
  final int order;
  final String topicAr;
  final List<String> goalsAr;
  final List<Pattern> patterns;
  final List<Chunk> chunks;
  final List<InputText> inputTexts;
  final List<Scenario> scenarios;
  final List<Lesson> lessons;
  final Task finalTask;

  /// تنبيه للمتعلم العربي: خطأ شائع بسبب الفرق بين العربية والإنجليزية.
  final String? noteAr;

  Pattern? pattern(String id) => patterns.where((p) => p.id == id).firstOrNull;

  Chunk? chunk(String id) {
    for (final c in chunks) {
      if (c.id == id) return c;
    }
    return null;
  }
}

class CanDo {
  const CanDo({required this.id, required this.textAr, required this.linkedTaskIds});

  factory CanDo.fromJson(Map<String, dynamic> j) => CanDo(
        id: j['id'] as String,
        textAr: j['text_ar'] as String,
        linkedTaskIds: _strings(j['linkedTaskIds']),
      );

  final String id;
  final String textAr;
  final List<String> linkedTaskIds;
}

/// إشارة إلى وحدة في المرحلة؛ [file] فارغ إذا لم تُكتب الوحدة بعد.
class UnitRef {
  const UnitRef({required this.id, required this.order, required this.topicAr, this.file});

  factory UnitRef.fromJson(Map<String, dynamic> j) => UnitRef(
        id: j['id'] as String,
        order: j['order'] as int,
        topicAr: j['topic_ar'] as String,
        file: j['file'] as String?,
      );

  final String id;
  final int order;
  final String topicAr;
  final String? file;

  bool get isWritten => file != null;
}

class Stage {
  const Stage({
    required this.id,
    required this.code,
    required this.titleAr,
    required this.levelMin,
    required this.levelMax,
    required this.units,
    required this.canDos,
    required this.gateTask,
  });

  factory Stage.fromJson(Map<String, dynamic> j) => Stage(
        id: j['id'] as String,
        code: j['code'] as String,
        titleAr: j['title_ar'] as String,
        levelMin: (j['levelMin'] as num).toDouble(),
        levelMax: (j['levelMax'] as num).toDouble(),
        units: _objects(j['units'], UnitRef.fromJson),
        canDos: _objects(j['canDos'], CanDo.fromJson),
        gateTask: Task.fromJson(j['gateTask'] as Map<String, dynamic>),
      );

  final String id;
  final String code;
  final String titleAr;
  final double levelMin;

  /// حد الانتقال: بداية المرحلة التالية على المقياس.
  final double levelMax;
  final List<UnitRef> units;
  final List<CanDo> canDos;
  final Task gateTask;
}
