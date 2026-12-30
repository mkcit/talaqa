import 'package:session_engine/session_engine.dart';
import 'package:talaqa/features/session/session_store.dart';

/// نسخة في الذاكرة من مخزن الجلسات للاختبارات: تسجل كل ما يُطلب منها.
class FakeSessionStore implements SessionStore {
  FakeSessionStore({this.active, Set<String>? completed}) : completed = completed ?? {};

  ActiveSession? active;
  final Set<String> completed;
  final events = <(String, Map<String, Object?>)>[];
  final checkpoints = <SessionCursor>[];
  int _ids = 0;

  List<String> get types => [for (final e in events) e.$1];

  @override
  Future<ActiveSession?> loadActive() async => active;

  @override
  Future<ActiveSession> start(SessionPlan plan) async {
    active = ActiveSession(
      sessionId: 's${++_ids}',
      unitId: plan.unitId,
      lessonId: plan.lessonId,
      mode: plan.mode,
      cursor: SessionCursor.start(),
    );
    events.add((SessionEvents.started, {'lessonId': plan.lessonId, 'mode': plan.mode.key}));
    return active!;
  }

  @override
  Future<ActiveSession> startReview(SessionPlan plan, int stepIndex) async => ActiveSession(
        sessionId: 's${++_ids}',
        unitId: plan.unitId,
        lessonId: plan.lessonId,
        mode: plan.mode,
        cursor: SessionCursor(stepIndex: stepIndex, stepElapsedSec: 0, totalElapsedSec: 0),
      );

  @override
  Future<void> checkpoint(String sessionId, SessionCursor cursor) async => checkpoints.add(cursor);

  @override
  Future<SessionCursor> advance(String sessionId, SessionPlan plan, SessionCursor cursor) async {
    events.add((SessionEvents.stepCompleted, {'stepIndex': cursor.stepIndex}));
    final next = cursor.next(plan);
    if (next.isComplete) {
      events.add((SessionEvents.completed, {'lessonId': plan.lessonId, 'mode': plan.mode.key}));
      if (plan.mode == SessionMode.full) completed.add(plan.lessonId);
      active = null;
    }
    return next;
  }

  @override
  Future<void> recordPersonalSentence(String sessionId, String chunkId, String text) async =>
      events.add((SessionEvents.personalSentence, {'chunkId': chunkId, 'text': text}));

  @override
  Future<void> recordComprehension(String sessionId, String textId, int question, bool correct) async =>
      events.add((SessionEvents.comprehension, {'textId': textId, 'question': question, 'correct': correct}));

  @override
  Future<void> recordReflection(String sessionId,
          {required String whatWorked, required String missingPhrase, required int? mood}) async =>
      events.add((SessionEvents.reflection, {'whatWorked': whatWorked, 'missingPhrase': missingPhrase, 'mood': mood}));

  @override
  Future<void> recordPartnerPromptCopied(String sessionId, String scenarioId) async =>
      events.add((SessionEvents.partnerPromptCopied, {'scenarioId': scenarioId}));

  @override
  Future<Set<String>> completedLessonIds() async => completed;
}
