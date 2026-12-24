import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../session/session_providers.dart';

typedef Streak = ({int current, int best, bool activeToday});

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// السلسلة من أيام النشاط. السلسلة لا تنقطع قبل نهاية اليوم: إن لم يتعلّم اليوم بعد
/// وتعلّم أمس، تبقى قائمة وتنتظر اليوم.
Streak computeStreak(Set<DateTime> activeDays, DateTime now) {
  final days = {for (final d in activeDays) _day(d)};
  final today = _day(now);
  final activeToday = days.contains(today);
  var cursor = activeToday ? today : today.subtract(const Duration(days: 1));
  var current = 0;
  // التاريخ بلا وقت، فطرح يوم يبقى صحيحاً عند تغيير التوقيت الصيفي.
  while (days.contains(cursor)) {
    current++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var best = 0, run = 0;
  DateTime? prev;
  for (final d in days.toList()..sort()) {
    run = prev != null && DateTime(prev.year, prev.month, prev.day + 1) == d ? run + 1 : 1;
    if (run > best) best = run;
    prev = d;
  }
  return (current: current, best: best, activeToday: activeToday);
}

/// الأيام التي بلغ فيها أحد أنواع الأحداث حدّه الأدنى (من streak.config.json).
Set<DateTime> activeDaysFrom(Iterable<({String type, DateTime at})> events, Map<String, int> minPerDay) {
  final counts = <(DateTime, String), int>{};
  for (final e in events) {
    final k = (_day(e.at.toLocal()), e.type);
    counts[k] = (counts[k] ?? 0) + 1;
  }
  return {
    for (final e in counts.entries)
      if (e.value >= (minPerDay[e.key.$2] ?? 1 << 30)) e.key.$1,
  };
}

/// أيام النشاط (بتوقيت الجهاز)، أساس السلسلة وملخص التقدّم.
final activeDaysProvider = FutureProvider<Set<DateTime>>((ref) async {
  // يُعاد الحساب كلما تحدّثت الصفحة الرئيسية أو عدّاد المراجعات (بعد جلسة أو مراجعة).
  ref.watch(homeStateProvider);
  ref.watch(reviewCountsProvider);
  final config =
      jsonDecode(await ref.read(assetReaderProvider)('assets/config/streak.config.json')) as Map<String, dynamic>;
  final minPerDay = (config['minEventsPerDay'] as Map<String, dynamic>).cast<String, int>();
  final db = ref.watch(databaseProvider);
  final learner = await ref.watch(learnerIdProvider.future);
  final rows =
      await (db.selectOnly(db.events)
            ..addColumns([db.events.type, db.events.createdAt])
            ..where(db.events.type.isIn(minPerDay.keys) & db.events.learnerId.equals(learner)))
          .get();
  final events = [for (final r in rows) (type: r.read(db.events.type)!, at: r.read(db.events.createdAt)!)];
  return activeDaysFrom(events, minPerDay);
});

final streakProvider = FutureProvider<Streak>(
  (ref) async => computeStreak(await ref.watch(activeDaysProvider.future), DateTime.now()),
);
