import 'package:assessment_engine/assessment_engine.dart';
import 'package:talaqa/features/evaluation/evaluation_store.dart';

class FakeEvaluationStore implements EvaluationStore {
  final queue = <QueuedEvaluation>[];
  final finished = <DoneEvaluation>[];
  final copied = <String>[];

  void add(String id) => queue.add(QueuedEvaluation(
        id: id,
        request: const EvalRequest(
          recordingId: 'r1',
          unitId: 'u',
          contextType: 'task',
          stageCode: 'A2.1',
          taskPrompt: 'Introduce yourself',
          targetChunks: [],
          rubric: 'r',
          transcript: 'hello my name is Mohammed',
        ),
        copied: false,
        createdAt: DateTime.utc(2026, 12, 12),
      ));

  @override
  Future<String> enqueue(EvalRequest request) async {
    final id = 'e${queue.length + 1}';
    queue.add(QueuedEvaluation(id: id, request: request, copied: false, createdAt: DateTime.utc(2026)));
    return id;
  }
  @override
  Future<List<QueuedEvaluation>> open() async => List.of(queue);
  @override
  Future<void> markCopied(List<String> ids) async => copied.addAll(ids);
  @override
  Future<ApplyOutcome> apply(List<EvaluatorResult> results) async {
    final applied = <String>[];
    for (final r in results) {
      final i = queue.indexWhere((q) => q.id == r.itemId);
      if (i < 0) continue;
      finished.add(DoneEvaluation(id: r.itemId, request: queue[i].request, result: r, recordedAt: DateTime.utc(2026, 12, 12)));
      queue.removeAt(i);
      applied.add(r.itemId);
    }
    return ApplyOutcome(applied: applied, unknown: const [], cardsAdded: applied.length);
  }

  @override
  Future<List<DoneEvaluation>> done() async => List.of(finished);
}

