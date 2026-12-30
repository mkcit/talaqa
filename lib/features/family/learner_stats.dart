import 'dart:convert';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:curriculum/curriculum.dart' show StepType;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:session_engine/session_engine.dart' show SessionMode;

import '../../core/db/database.dart' show AppDatabase;
import '../../core/providers.dart';
import '../../core/audio/recording_store.dart' show RecordingEvents;
import '../evaluation/evaluation_store.dart' show EvaluationEvents;
import '../kids/kids_data.dart' show KidsEvents;
import '../memory/card_store.dart' show CardEvents;
import '../progress/progress_data.dart';
import '../session/session_providers.dart';
import '../session/session_store.dart' show SessionEvents;
import '../streak/streak.dart';

/// ملخص متعلم واحد، محسوب من سجل أحداثه فقط. السجل هو ما يصل بالمزامنة من أي جهاز،
/// فالحساب نفسه يعمل للحساب المفتوح هنا ولابنٍ يتعلّم على جهاز آخر.
class LearnerStats {
  const LearnerStats({
    required this.minutesByDay,
    required this.streak,
    required this.activeDays,
    required this.lessonsDone,
    required this.steps,
    required this.cardsReviewed,
    this.kidsRounds = 0,
    required this.comprehension,
    required this.stageId,
    required this.lastLessonId,
    required this.lastActive,
    required this.level,
  });

  /// دقائق التدريب لآخر 7 أيام، من الأقدم إلى اليوم.
  final List<int> minutesByDay;
  final Streak streak;
  final int activeDays;
  final int lessonsDone;

  /// الخطوات المكتملة لكل نوع نشاط.
  final Map<StepType, int> steps;
  final int cardsReviewed;

  /// جولات ألعاب الكلمات المكتملة (شاشة الأطفال).
  final int kidsRounds;
  final ({int correct, int total}) comprehension;
  final String? stageId;
  final String? lastLessonId;
  final DateTime? lastActive;

  /// آخر يوم له تقدير مهارات (قد لا يوجد قبل أول تسجيلات وتقييمات).
  final DayLevel? level;

  int get todayMinutes => minutesByDay.last;
  int get weekMinutes => minutesByDay.fold(0, (a, b) => a + b);

  /// أيام منذ آخر نشاط (null إن لم يبدأ بعد).
  int? daysSinceActive(DateTime now) {
    if (lastActive == null) return null;
    final a = lastActive!.toLocal();
    return DateTime(now.year, now.month, now.day).difference(DateTime(a.year, a.month, a.day)).inDays;
  }
}

typedef LoggedEvent = ({String type, DateTime at, Map<String, dynamic> payload});

DateTime _day(DateTime t) {
  final l = t.toLocal();
  return DateTime(l.year, l.month, l.day);
}

LearnerStats computeLearnerStats(
  List<LoggedEvent> events, {
  required Map<String, int> streakMinPerDay,
  required AssessmentConfig assessment,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final week = [for (var i = 6; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
  final seconds = {for (final d in week) d: 0.0};
  final steps = <StepType, int>{};
  final lessons = <String>{};
  var reviewed = 0, correct = 0, answered = 0, kids = 0;
  String? stage, lastLesson;
  DateTime? lastActive;
  final metrics = <MetricRow>[];
  final recordings = <RecordingRow>[];
  final recordedAt = <String, DateTime>{};
  final ai = <AiScoreRow>[];

  for (final e in events..sort((a, b) => a.at.compareTo(b.at))) {
    final p = e.payload;
    switch (e.type) {
      case SessionEvents.stepCompleted:
        final d = _day(e.at);
        if (seconds.containsKey(d)) seconds[d] = seconds[d]! + ((p['elapsedSec'] as num?) ?? 0);
        if (StepType.tryParse(p['type'] as String? ?? '') case final t?) steps[t] = (steps[t] ?? 0) + 1;
        lastActive = e.at;
      case CardEvents.reviewed:
        final d = _day(e.at);
        if (seconds.containsKey(d)) seconds[d] = seconds[d]! + ((p['durationMs'] as num?) ?? 0) / 1000;
        reviewed++;
        lastActive = e.at;
      case KidsEvents.round:
        final d = _day(e.at);
        if (seconds.containsKey(d)) seconds[d] = seconds[d]! + ((p['elapsedSec'] as num?) ?? 0);
        if (p['completed'] == true) kids++;
        lastActive = e.at;
      case SessionEvents.completed:
        if (p['lessonId'] case final String id) {
          lessons.add(id);
          // مراجعة درس قديم لا تجعله «آخر درس».
          if (p['mode'] != SessionMode.review.key) lastLesson = id;
        }
      case SessionEvents.comprehension:
        answered++;
        if (p['correct'] == true) correct++;
      case StageSettings.selectedEvent:
        stage = p['stageId'] as String? ?? stage;
      case RecordingEvents.saved:
        final id = p['recordingId'] as String?;
        if (id == null) break;
        recordedAt[id] = e.at;
        recordings.add((
          id: id,
          contextType: p['contextType'] as String? ?? '',
          durationSec: ((p['durationSec'] as num?) ?? 0).toDouble(),
          recordedAt: e.at,
          hasAudio: false,
        ));
        for (final MapEntry(:key, :value) in ((p['metrics'] as Map?) ?? const {}).entries) {
          final spec = assessment.metrics[key];
          if (spec == null || value is! num || !value.isFinite) continue;
          metrics.add((
            metricKey: key as String,
            levelValue: toLevelValue(value.toDouble(), spec.thresholds, scaleMin: assessment.scaleMin),
            recordedAt: e.at,
          ));
        }
      case EvaluationEvents.applied:
        final dims = <Dimension, double>{};
        for (final MapEntry(:key, :value) in ((p['dimensions'] as Map?) ?? const {}).entries) {
          final d = Dimension.values.where((x) => x.key == key).firstOrNull;
          if (d != null && value is num) dims[d] = value.toDouble();
        }
        if (dims.isNotEmpty) ai.add((recordedAt: recordedAt[p['recordingId']] ?? e.at, scores: dims));
    }
  }

  final active = activeDaysFrom([for (final e in events) (type: e.type, at: e.at.toLocal())], streakMinPerDay);
  final history = computeLevelHistory(
    buildDaySamples(metrics: metrics, evaluations: ai, recordings: recordings, config: assessment),
    assessment,
  );
  return LearnerStats(
    minutesByDay: [for (final d in week) (seconds[d]! / 60).round()],
    streak: computeStreak(active, now),
    activeDays: active.length,
    lessonsDone: lessons.length,
    steps: steps,
    cardsReviewed: reviewed,
    kidsRounds: kids,
    comprehension: (correct: correct, total: answered),
    stageId: stage,
    lastLessonId: lastLesson,
    lastActive: lastActive,
    level: history.latest,
  );
}

/// أنواع الأحداث التي يحتاجها الملخص (لا نقرأ السجل كله).
const statEventTypes = [
  SessionEvents.stepCompleted,
  SessionEvents.completed,
  SessionEvents.comprehension,
  CardEvents.reviewed,
  KidsEvents.round,
  StageSettings.selectedEvent,
  RecordingEvents.saved,
  EvaluationEvents.applied,
];

Future<List<LoggedEvent>> loadStatEvents(AppDatabase db, String learnerId) async {
  final rows = await (db.select(
    db.events,
  )..where((e) => e.learnerId.equals(learnerId) & e.type.isIn(statEventTypes))).get();
  return [
    for (final r in rows) (type: r.type, at: r.createdAt, payload: jsonDecode(r.payload) as Map<String, dynamic>),
  ];
}

/// إعدادات المتابعة العائلية.
typedef FamilyConfig = ({int inactiveAlertDays, int passwordMinLength});

final familyConfigProvider = FutureProvider<FamilyConfig>((ref) async {
  final j = jsonDecode(await ref.read(assetReaderProvider)('assets/config/family.config.json')) as Map<String, dynamic>;
  return (inactiveAlertDays: j['inactiveAlertDays'] as int, passwordMinLength: j['passwordMinLength'] as int);
});

final _streakMinProvider = FutureProvider<Map<String, int>>((ref) async {
  final j = jsonDecode(await ref.read(assetReaderProvider)('assets/config/streak.config.json')) as Map<String, dynamic>;
  return (j['minEventsPerDay'] as Map<String, dynamic>).cast<String, int>();
});

/// ملخص أي حساب بمعرّفه (المفتوح، أو ابن في لوحة الوالدين).
final learnerStatsProvider = FutureProvider.family<LearnerStats, String>((ref, learnerId) async {
  ref.watch(homeStateProvider); // يُعاد بعد كل جلسة.
  final db = ref.watch(databaseProvider);
  return computeLearnerStats(
    await loadStatEvents(db, learnerId),
    streakMinPerDay: await ref.watch(_streakMinProvider.future),
    assessment: await ref.watch(assessmentConfigProvider.future),
    now: DateTime.now(),
  );
});
