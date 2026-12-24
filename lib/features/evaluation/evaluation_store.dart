import 'dart:convert';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/drift.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:uuid/uuid.dart';

import '../../core/audio/recording_store.dart';
import '../../core/db/database.dart';
import '../../core/db/event_log.dart';
import '../memory/card_store.dart';

abstract final class EvaluationEvents {
  static const queued = 'evaluation_queued';
  static const copied = 'evaluation_copied';
  static const applied = 'evaluation_applied';
}

/// ما يحتاجه المقيّم عن تسجيل واحد، يُحفظ مع العنصر حتى يُبنى النص لاحقاً.
class EvalRequest {
  const EvalRequest({
    required this.recordingId,
    required this.unitId,
    required this.contextType,
    required this.stageCode,
    required this.taskPrompt,
    required this.targetChunks,
    required this.rubric,
    required this.transcript,
    this.durationSec,
  });

  final String recordingId;
  final String unitId;

  /// task أو conversation أو placement.
  final String contextType;
  final String stageCode;
  final String taskPrompt;
  final List<String> targetChunks;
  final String rubric;
  final String transcript;
  final double? durationSec;

  Map<String, Object?> toJson() => {
    'recordingId': recordingId,
    'unitId': unitId,
    'contextType': contextType,
    'stageCode': stageCode,
    'taskPrompt': taskPrompt,
    'targetChunks': targetChunks,
    'rubric': rubric,
    'transcript': transcript,
    'durationSec': durationSec,
  };

  factory EvalRequest.fromJson(Map<String, dynamic> j) => EvalRequest(
    recordingId: j['recordingId'] as String,
    unitId: j['unitId'] as String,
    contextType: j['contextType'] as String,
    stageCode: j['stageCode'] as String,
    taskPrompt: j['taskPrompt'] as String,
    targetChunks: [for (final c in j['targetChunks'] as List) c as String],
    rubric: j['rubric'] as String,
    transcript: j['transcript'] as String,
    durationSec: (j['durationSec'] as num?)?.toDouble(),
  );

  EvalItem toItem(String itemId) => EvalItem(
    itemId: itemId,
    stageCode: stageCode,
    taskPrompt: taskPrompt,
    targetChunks: targetChunks,
    transcript: transcript,
    rubric: rubric,
    durationSec: durationSec,
  );
}

class QueuedEvaluation {
  const QueuedEvaluation({required this.id, required this.request, required this.copied, required this.createdAt});
  final String id;
  final EvalRequest request;
  final bool copied;
  final DateTime createdAt;
}

class DoneEvaluation {
  const DoneEvaluation({required this.id, required this.request, required this.result, required this.recordedAt});
  final String id;
  final EvalRequest request;
  final EvaluatorResult result;

  /// تاريخ التسجيل الأصلي: التقييم يُحسب بيومه لا بيوم اللصق.
  final DateTime recordedAt;
}

class ApplyOutcome {
  const ApplyOutcome({required this.applied, required this.unknown, required this.cardsAdded});
  final List<String> applied;
  final List<String> unknown;
  final int cardsAdded;
}

abstract interface class EvaluationStore {
  Future<String> enqueue(EvalRequest request);
  Future<List<QueuedEvaluation>> open();
  Future<void> markCopied(List<String> ids);
  Future<ApplyOutcome> apply(List<EvaluatorResult> results);
  Future<List<DoneEvaluation>> done();
}

class DriftEvaluationStore implements EvaluationStore {
  DriftEvaluationStore(this._db, this._log, this._learnerId, this._assessment, this._cards);
  final AppDatabase _db;
  final EventLog _log;
  final String _learnerId;
  final AssessmentConfig _assessment;
  final CardStore _cards;
  static const _uuid = Uuid();
  static const _open = ['pending', 'copied'];

  /// معرّف قصير يسهل على Claude نسخه كما هو.
  static String _shortId() => 'e${_uuid.v4().replaceAll('-', '').substring(0, 8)}';

  @override
  Future<String> enqueue(EvalRequest request) async {
    final id = _shortId();
    await _db.transaction(() async {
      await _db
          .into(_db.pendingEvaluations)
          .insert(
            PendingEvaluationsCompanion.insert(
              id: id,
              role: 'evaluator',
              sourceId: request.recordingId,
              promptText: jsonEncode(request.toJson()),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      await _log.append(
        learnerId: _learnerId,
        type: EvaluationEvents.queued,
        payload: {'evaluationId': id, 'recordingId': request.recordingId, 'contextType': request.contextType},
      );
    });
    return id;
  }

  @override
  Future<List<QueuedEvaluation>> open() async {
    // طابور الحساب المفتوح فقط: كل تقييم مرتبط بتسجيل صاحبه.
    final q =
        _db.select(_db.pendingEvaluations).join([
            innerJoin(_db.recordings, _db.recordings.id.equalsExp(_db.pendingEvaluations.sourceId)),
          ])
          ..where(_db.pendingEvaluations.status.isIn(_open) & _db.recordings.learnerId.equals(_learnerId))
          ..orderBy([OrderingTerm.asc(_db.pendingEvaluations.createdAt)]);
    final rows = [for (final j in await q.get()) j.readTable(_db.pendingEvaluations)];
    return [
      for (final r in rows)
        QueuedEvaluation(
          id: r.id,
          request: EvalRequest.fromJson(jsonDecode(r.promptText) as Map<String, dynamic>),
          copied: r.status == 'copied',
          createdAt: r.createdAt,
        ),
    ];
  }

  @override
  Future<void> markCopied(List<String> ids) async {
    if (ids.isEmpty) return;
    await _db.transaction(() async {
      await (_db.update(_db.pendingEvaluations)..where((p) => p.id.isIn(ids) & p.status.equals('pending'))).write(
        const PendingEvaluationsCompanion(status: Value('copied')),
      );
      await _log.append(learnerId: _learnerId, type: EvaluationEvents.copied, payload: {'evaluationIds': ids});
    });
  }

  @override
  Future<ApplyOutcome> apply(List<EvaluatorResult> results) async {
    final open = {for (final q in await this.open()) q.id: q};
    final applied = <String>[];
    final cards = <StudyCard>[];
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      for (final r in results) {
        final q = open[r.itemId];
        if (q == null) continue;
        final metrics = metricsFromEvaluation(r, durationSec: q.request.durationSec);
        await insertMetricSamples(_db, q.request.recordingId, metrics, _assessment);
        await (_db.update(_db.pendingEvaluations)..where((p) => p.id.equals(q.id))).write(
          PendingEvaluationsCompanion(
            status: const Value('done'),
            resultJson: Value(jsonEncode(r.raw)),
            completedAt: Value(now),
          ),
        );
        await _log.append(
          learnerId: _learnerId,
          type: EvaluationEvents.applied,
          payload: {
            'evaluationId': q.id,
            'recordingId': q.request.recordingId,
            'metrics': metrics,
            'dimensions': {for (final e in r.dimensions.entries) e.key.key: e.value.score},
          },
        );
        applied.add(q.id);
        cards.addAll(errorCards(q.id, q.request.unitId, r, now));
      }
    });
    final added = cards.isEmpty ? 0 : await _cards.addCards(cards);
    return ApplyOutcome(
      applied: applied,
      unknown: [
        for (final r in results)
          if (!open.containsKey(r.itemId)) r.itemId,
      ],
      cardsAdded: added,
    );
  }

  @override
  Future<List<DoneEvaluation>> done() async {
    final q =
        _db.select(_db.pendingEvaluations).join([
            innerJoin(_db.recordings, _db.recordings.id.equalsExp(_db.pendingEvaluations.sourceId)),
          ])
          ..where(_db.pendingEvaluations.status.equals('done') & _db.recordings.learnerId.equals(_learnerId))
          ..orderBy([OrderingTerm.asc(_db.recordings.createdAt)]);
    final out = <DoneEvaluation>[];
    for (final row in await q.get()) {
      final p = row.readTable(_db.pendingEvaluations);
      final parsed = parseEvaluatorOutput(p.resultJson!);
      if (!parsed.ok) continue;
      out.add(
        DoneEvaluation(
          id: p.id,
          request: EvalRequest.fromJson(jsonDecode(p.promptText) as Map<String, dynamic>),
          result: parsed.results.single,
          recordedAt: row.readTable(_db.recordings).createdAt,
        ),
      );
    }
    return out;
  }
}

/// بطاقات «صحّح الخطأ» من أهم أخطاء المتعلم (FR-24): ما اختاره المقيّم في
/// topErrors، وإلا الأخطاء الكبيرة، وكلاهما بلا أخطاء التحويل الآلي، بحد 3.
List<StudyCard> errorCards(String evaluationId, String unitId, EvaluatorResult r, DateTime now) {
  final picked = r.topErrors.isNotEmpty
      ? [for (final i in r.topErrors) (i, r.errors[i])]
      : [
          for (final (i, e) in r.errors.indexed)
            if (e.major) (i, e),
        ];
  return [
    for (final (i, e) in picked.where((x) => !x.$2.asrSuspect).take(3))
      cardForError(
        errorId: '$evaluationId.e$i',
        unitId: unitId,
        original: e.original,
        correction: e.correction,
        explanationAr: e.explanationAr,
        now: now,
      ),
  ];
}
