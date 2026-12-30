import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:session_engine/session_engine.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/database.dart';
import '../../core/db/event_log.dart';

/// أنواع أحداث الجلسة في السجل.
abstract final class SessionEvents {
  static const started = 'session_started';
  static const stepCompleted = 'step_completed';
  static const completed = 'session_completed';
  static const personalSentence = 'personal_sentence';
  static const comprehension = 'comprehension_answered';
  static const reflection = 'reflection';
  static const partnerPromptCopied = 'partner_prompt_copied';
}

/// جلسة لم تنتهِ بعد، تكفي لإعادة بناء خطتها وموضعها.
class ActiveSession {
  const ActiveSession({
    required this.sessionId,
    required this.unitId,
    required this.lessonId,
    required this.mode,
    required this.cursor,
  });

  final String sessionId;
  final String unitId;
  final String lessonId;
  final SessionMode mode;
  final SessionCursor cursor;
}

/// كل ما تحفظه شاشة الجلسة. الواجهة لا تعرف كيف يُحفظ، فتُختبر بنسخة وهمية.
abstract interface class SessionStore {
  Future<ActiveSession?> loadActive();
  Future<ActiveSession> start(SessionPlan plan);

  /// يفتح درساً منجزاً للمراجعة من خطوة يختارها المتعلم. الجلسة الجارية تبقى كما هي.
  Future<ActiveSession> startReview(SessionPlan plan, int stepIndex);
  Future<void> checkpoint(String sessionId, SessionCursor cursor);

  /// يُنهي الخطوة الحالية ويعيد الموضع الجديد؛ بعد آخر خطوة تنتهي الجلسة.
  Future<SessionCursor> advance(String sessionId, SessionPlan plan, SessionCursor cursor);
  Future<void> recordPersonalSentence(String sessionId, String chunkId, String text);

  /// إجابة سؤال فهم بعد الاستماع (أساس قياس الاستماع لاحقاً).
  Future<void> recordComprehension(String sessionId, String textId, int question, bool correct);
  Future<void> recordReflection(String sessionId,
      {required String whatWorked, required String missingPhrase, required int? mood});
  Future<void> recordPartnerPromptCopied(String sessionId, String scenarioId);

  /// الدروس التي أُنجزت بجلسة كاملة.
  Future<Set<String>> completedLessonIds();
}

class DriftSessionStore implements SessionStore {
  DriftSessionStore(this._db, this._log, this._learnerId, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final EventLog _log;
  final String _learnerId;
  final Uuid _uuid;

  static const _active = 'active';
  static const _done = 'completed';

  /// مراجعة درس قديم: ليست جلسة جارية، فلا تظهر في «أكمل جلستك».
  static const _review = 'review';

  DateTime get _now => DateTime.now().toUtc();

  @override
  Future<ActiveSession?> loadActive() async {
    final row = await (_db.select(_db.sessionProgress)
          ..where((s) => s.status.equals(_active) & s.learnerId.equals(_learnerId))
          ..orderBy([(s) => OrderingTerm.desc(s.updatedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    return ActiveSession(
      sessionId: row.sessionId,
      unitId: row.unitId,
      lessonId: row.lessonId,
      mode: SessionMode.fromKey(row.mode),
      cursor: SessionCursor(
        stepIndex: row.stepIndex,
        stepElapsedSec: row.stepElapsedSec,
        totalElapsedSec: row.totalElapsedSec,
      ),
    );
  }

  @override
  Future<ActiveSession> start(SessionPlan plan) => _db.transaction(() async {
        // جلسة واحدة جارية في كل وقت: أي جلسة قديمة لم تكتمل تُغلق.
        await (_db.update(_db.sessionProgress)
              ..where((s) => s.status.equals(_active) & s.learnerId.equals(_learnerId)))
            .write(const SessionProgressCompanion(status: Value('abandoned')));
        return _open(plan, SessionCursor.start(), _active);
      });

  @override
  Future<ActiveSession> startReview(SessionPlan plan, int stepIndex) => _db.transaction(
        () => _open(plan, SessionCursor(stepIndex: stepIndex, stepElapsedSec: 0, totalElapsedSec: 0), _review),
      );

  Future<ActiveSession> _open(SessionPlan plan, SessionCursor cursor, String status) async {
        final id = _uuid.v4();
        await _db.into(_db.sessionProgress).insert(SessionProgressCompanion.insert(
              sessionId: id,
              learnerId: _learnerId,
              unitId: plan.unitId,
              lessonId: plan.lessonId,
              mode: plan.mode.key,
              stepIndex: cursor.stepIndex,
              stepElapsedSec: 0,
              totalElapsedSec: 0,
              status: status,
              startedAt: _now,
              updatedAt: _now,
            ));
        await _log.append(learnerId: _learnerId, type: SessionEvents.started, payload: {
          'sessionId': id,
          'unitId': plan.unitId,
          'lessonId': plan.lessonId,
          'mode': plan.mode.key,
          'steps': [for (final s in plan.steps) s.type.key],
        });
        return ActiveSession(
            sessionId: id, unitId: plan.unitId, lessonId: plan.lessonId, mode: plan.mode, cursor: cursor);
      }

  @override
  Future<void> checkpoint(String sessionId, SessionCursor cursor) =>
      (_db.update(_db.sessionProgress)..where((s) => s.sessionId.equals(sessionId))).write(
        SessionProgressCompanion(
          stepIndex: Value(cursor.stepIndex),
          stepElapsedSec: Value(cursor.stepElapsedSec),
          totalElapsedSec: Value(cursor.totalElapsedSec),
          updatedAt: Value(_now),
        ),
      );

  @override
  Future<SessionCursor> advance(String sessionId, SessionPlan plan, SessionCursor cursor) =>
      _db.transaction(() async {
        final step = plan.steps[cursor.stepIndex];
        await _log.append(learnerId: _learnerId, type: SessionEvents.stepCompleted, payload: {
          'sessionId': sessionId,
          'stepIndex': cursor.stepIndex,
          'type': step.type.key,
          'elapsedSec': cursor.stepElapsedSec,
        });
        final next = cursor.next(plan);
        await checkpoint(sessionId, next);
        if (next.isComplete) {
          await (_db.update(_db.sessionProgress)..where((s) => s.sessionId.equals(sessionId)))
              .write(SessionProgressCompanion(status: const Value(_done), updatedAt: Value(_now)));
          await _log.append(learnerId: _learnerId, type: SessionEvents.completed, payload: {
            'sessionId': sessionId,
            'unitId': plan.unitId,
            'lessonId': plan.lessonId,
            'mode': plan.mode.key,
            'totalElapsedSec': next.totalElapsedSec,
          });
        }
        return next;
      });

  @override
  Future<void> recordPersonalSentence(String sessionId, String chunkId, String text) =>
      _log.append(learnerId: _learnerId, type: SessionEvents.personalSentence, payload: {
        'sessionId': sessionId,
        'chunkId': chunkId,
        'text': text,
      });

  @override
  Future<void> recordComprehension(String sessionId, String textId, int question, bool correct) =>
      _log.append(learnerId: _learnerId, type: SessionEvents.comprehension, payload: {
        'sessionId': sessionId,
        'textId': textId,
        'question': question,
        'correct': correct,
      });

  @override
  Future<void> recordReflection(String sessionId,
          {required String whatWorked, required String missingPhrase, required int? mood}) =>
      _log.append(learnerId: _learnerId, type: SessionEvents.reflection, payload: {
        'sessionId': sessionId,
        'whatWorked': whatWorked,
        'missingPhrase': missingPhrase,
        'mood': mood,
      });

  @override
  Future<void> recordPartnerPromptCopied(String sessionId, String scenarioId) =>
      _log.append(learnerId: _learnerId, type: SessionEvents.partnerPromptCopied, payload: {
        'sessionId': sessionId,
        'scenarioId': scenarioId,
      });

  @override
  Future<Set<String>> completedLessonIds() async {
    final rows = await (_db.select(_db.events)
          ..where((e) => e.type.equals(SessionEvents.completed) & e.learnerId.equals(_learnerId)))
        .get();
    return {
      for (final r in rows)
        if (jsonDecode(r.payload) case {'mode': 'full', 'lessonId': final String id}) id,
    };
  }
}
