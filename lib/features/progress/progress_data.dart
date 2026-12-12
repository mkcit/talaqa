
import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/drift.dart';

import '../../core/db/database.dart';
import '../evaluation/evaluation_store.dart';

/// عيّنة مؤشر محفوظة مع يوم تسجيلها.
typedef MetricRow = ({String metricKey, double levelValue, DateTime recordedAt});

/// تسجيل للحساب: يومه ومدته ونوعه.
typedef RecordingRow = ({String id, String contextType, double durationSec, DateTime recordedAt, bool hasAudio});

/// أنواع التسجيل التي تُعد كلاماً للمتعلم في حساب الثقة.
const speechContexts = {'shadowing', 'guided', 'task', 'fluency_432', 'conversation', 'placement'};

/// يجمع العيّنات في أيام (بتوقيت الجهاز): الجلسة اليومية هي وحدة القياس، فعشرات
/// جمل المحاكاة في يوم واحد تصير عيّنة نطق واحدة لا عشرات خطوات تنعيم.
List<DaySample> buildDaySamples({
  required List<MetricRow> metrics,
  required List<DoneEvaluation> evaluations,
  required List<RecordingRow> recordings,
  required AssessmentConfig config,
}) {
  DateTime dayOf(DateTime t) {
    final l = t.toLocal();
    return DateTime(l.year, l.month, l.day);
  }

  final objective = <DateTime, Map<Dimension, List<double>>>{};
  for (final m in metrics) {
    final spec = config.metrics[m.metricKey];
    if (spec == null) continue;
    (objective.putIfAbsent(dayOf(m.recordedAt), () => {})[spec.dimension] ??= []).add(m.levelValue);
  }
  final aiSums = <DateTime, Map<Dimension, List<double>>>{};
  for (final e in evaluations) {
    final day = aiSums.putIfAbsent(dayOf(e.recordedAt), () => {});
    for (final MapEntry(:key, :value) in e.result.dimensions.entries) {
      (day[key] ??= []).add(value.score);
    }
  }
  final speech = <DateTime, ({int n, double minutes})>{};
  for (final r in recordings) {
    if (!speechContexts.contains(r.contextType) || r.durationSec <= 0) continue;
    final d = dayOf(r.recordedAt);
    final prev = speech[d] ?? (n: 0, minutes: 0.0);
    speech[d] = (n: prev.n + 1, minutes: prev.minutes + r.durationSec / 60);
  }
  final days = {...objective.keys, ...aiSums.keys}.toList()..sort();
  return [
    for (final d in days)
      DaySample(
        day: d,
        objective: objective[d] ?? const {},
        ai: {
          for (final MapEntry(:key, :value) in (aiSums[d] ?? const <Dimension, List<double>>{}).entries)
            key: value.reduce((a, b) => a + b) / value.length,
        },
        speechSamples: speech[d]?.n ?? 0,
        speechMinutes: speech[d]?.minutes ?? 0,
      ),
  ];
}

/// تسجيلا «قبل وبعد» (FR-34): أول وآخر تسجيل كلام حر فيه صوت.
({RecordingRow? before, RecordingRow? after}) beforeAfter(List<RecordingRow> recordings) {
  const free = {'task', 'placement', 'fluency_432'};
  final withAudio = [for (final r in recordings) if (r.hasAudio && free.contains(r.contextType)) r]
    ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  if (withAudio.isEmpty) return (before: null, after: null);
  return (before: withAudio.first, after: withAudio.length > 1 ? withAudio.last : null);
}

/// قراءة ما يلزم لوحة التقدم من القاعدة.
class ProgressRepository {
  ProgressRepository(this._db);
  final AppDatabase _db;

  Future<List<MetricRow>> metrics() async {
    final q = _db.select(_db.metricSamples).join([
      innerJoin(_db.recordings, _db.recordings.id.equalsExp(_db.metricSamples.recordingId)),
    ]);
    return [
      for (final row in await q.get())
        (
          metricKey: row.readTable(_db.metricSamples).metricKey,
          levelValue: row.readTable(_db.metricSamples).levelValue,
          recordedAt: row.readTable(_db.recordings).createdAt,
        ),
    ];
  }

  Future<List<RecordingRow>> recordings() async {
    final rows = await _db.select(_db.recordings).get();
    return [
      for (final r in rows)
        (id: r.id, contextType: r.contextType, durationSec: r.durationSec, recordedAt: r.createdAt, hasAudio: r.codec != 'none'),
    ];
  }

  Future<Uint8List?> audio(String recordingId) async =>
      (await (_db.select(_db.recordingData)..where((d) => d.recordingId.equals(recordingId))).getSingleOrNull())?.wav;
}
