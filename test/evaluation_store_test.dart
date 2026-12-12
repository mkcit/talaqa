import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaqa/core/audio/audio_services.dart';
import 'package:talaqa/core/audio/recording_store.dart';
import 'package:talaqa/core/db/database.dart';
import 'package:talaqa/core/db/event_log.dart';
import 'package:talaqa/features/evaluation/evaluation_store.dart';
import 'package:talaqa/features/memory/card_store.dart';

Map<String, dynamic> _read(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

/// نتيجة مقيّم صالحة لعنصر [id].
String resultFor(String id, {List<int> top = const [0, 1]}) => '```json\n${jsonEncode([
      {
        'itemId': id,
        'wordCount': 100,
        'clauseCount': 10,
        'errorFreeClauses': 7,
        'asUnits': 10,
        'interactionMoves': 0,
        'discourseMarkers': ['but', 'so'],
        'errors': [
          {'type': 'grammar', 'original': 'I am live here', 'correction': 'I live here', 'explanation_ar': 'بلا am', 'severity': 'major', 'asrSuspect': false},
          {'type': 'vocabulary', 'original': 'I life', 'correction': 'I live', 'explanation_ar': 'تحويل؟', 'severity': 'minor', 'asrSuspect': true},
          {'type': 'missing_word', 'original': 'go school', 'correction': 'go to school', 'explanation_ar': 'نحتاج to', 'severity': 'major', 'asrSuspect': false},
        ],
        'dimensionEstimates': {
          for (final d in ['fluency', 'accuracy', 'range', 'interaction', 'coherence']) d: {'score': 2.3, 'reason_ar': 'سبب'},
        },
        'rubricScores': [],
        'targetChunksUsed': [],
        'feedback_ar': {
          'strengths': ['واضح'],
          'topErrors': top,
          'suggestedChunk': {'en': 'By the way', 'ar': 'بالمناسبة'},
        },
      },
    ])}\n```';

void main() {
  late AppDatabase db;
  late EventLog log;
  late DriftEvaluationStore store;
  late DriftRecordingStore recordings;
  late DriftCardStore cards;
  final assessment = AssessmentConfig.fromJson(_read('assets/config/assessment.config.json'));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(setup: configureNativeSqlite));
    log = EventLog(db);
    final learner = await log.ensureLearner();
    cards = DriftCardStore(db, log, learner);
    recordings = DriftRecordingStore(db, log, learner, assessment);
    store = DriftEvaluationStore(db, log, learner, assessment, cards);
  });
  tearDown(() => db.close());

  Future<String> queueTask() async {
    final rec = await recordings.save(
      contextType: 'task',
      contextId: 'u1/final',
      take: const Take(durationSec: 60, transcript: 'hello I am live here', engine: 'fake'),
    );
    return store.enqueue(EvalRequest(
      recordingId: rec,
      unitId: 'a2_1.u01',
      contextType: 'task',
      stageCode: 'A2.1',
      taskPrompt: 'Introduce yourself',
      targetChunks: const ['Nice to meet you'],
      rubric: 'المحتوى',
      transcript: 'hello I am live here',
      durationSec: 60,
    ));
  }

  test('الطابور: إضافة بمعرّف قصير، ثم نسخ', () async {
    final id = await queueTask();
    expect(id, matches(RegExp(r'^e[0-9a-f]{8}$')));
    var open = await store.open();
    expect(open.single.request.taskPrompt, 'Introduce yourself');
    expect(open.single.copied, isFalse);
    await store.markCopied([id]);
    await store.markCopied(const []);
    open = await store.open();
    expect(open.single.copied, isTrue);
    expect(open.single.request.toItem(id).durationSec, 60);
  });

  test('تطبيق النتيجة: مؤشرات على التسجيل، وبطاقات من الأخطاء الحقيقية، وحدث', () async {
    final id = await queueTask();
    final parsed = parseEvaluatorOutput(resultFor(id));
    final out = await store.apply([...parsed.results, ...parseEvaluatorOutput(resultFor('zzz')).results]);
    expect(out.applied, [id]);
    expect(out.unknown, ['zzz']);
    expect(out.cardsAdded, 1, reason: 'topErrors = [0، 1] والثاني خطأ تحويل آلي');
    expect(await store.open(), isEmpty);

    final samples = {for (final m in await db.select(db.metricSamples).get()) m.metricKey: m.rawValue};
    expect(samples['errorsPer100Words'], 2, reason: 'خطآن حقيقيان من مئة كلمة');
    expect(samples['errorFreeClausePct'], 70);
    expect(samples['meanAsUnitLength'], 10);
    expect(samples['discourseMarkersPer200Words'], 4);
    expect(samples.containsKey('interactionMovesPer5Min'), isTrue);

    final card = (await cards.allCards()).single;
    expect(card.promptEn, 'I am live here');
    expect(card.answerEn, 'I live here');

    final done = (await store.done()).single;
    expect(done.result.itemId, id);
    expect(done.request.contextType, 'task');
    final types = [for (final e in await db.select(db.events).get()) e.type];
    expect(types, containsAll([EvaluationEvents.queued, EvaluationEvents.applied]));

    // اللصق مرة ثانية لا يكرر شيئاً
    final again = await store.apply(parsed.results);
    expect(again.applied, isEmpty);
    expect(again.unknown, [id]);
  });

  test('بلا topErrors: الأخطاء الكبيرة الحقيقية، بحد 3', () async {
    final id = await queueTask();
    final r = parseEvaluatorOutput(resultFor(id, top: const [])).results.single;
    final made = errorCards(id, 'u', r, DateTime.utc(2026));
    expect(made.map((c) => c.answerEn), ['I live here', 'go to school']);
  });
}
