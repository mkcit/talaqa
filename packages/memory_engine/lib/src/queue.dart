import 'cards.dart';
import 'config.dart';
import 'scheduler.dart';

/// طابور مراجعة اليوم:
/// 1. البطاقات المستحقة (رُوجعت من قبل وحان موعدها) بترتيب موعدها.
/// 2. ثم الجديدة حتى [newAllowed]، ولا جديد إذا تجاوز المستحق الحد.
/// 3. ثم الدمج المتداخل: لا تتتالى أكثر من بطاقتين من الوحدة نفسها ما أمكن.
/// 4. ثم القص إلى [limit] (ما يتسع له وقت الخطوة).
List<StudyCard> buildReviewQueue(
  List<StudyCard> cards, {
  required DateTime now,
  required int newAllowed,
  required MemoryConfig config,
  required int limit,
}) {
  final due = [for (final c in cards) if (!c.isNew && !c.due.isAfter(now)) c]
    ..sort((a, b) => a.due.compareTo(b.due));
  final fresh = [for (final c in cards) if (c.isNew) c]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final allowed = due.length > config.maxDueBeforeNoNew ? 0 : newAllowed.clamp(0, fresh.length);
  final ordered = _interleave([...due, ...fresh.take(allowed)], config.maxConsecutiveSameUnit);
  return ordered.take(limit).toList();
}

List<StudyCard> _interleave(List<StudyCard> cards, int maxRun) {
  final left = [...cards];
  final out = <StudyCard>[];
  bool wouldRepeat(StudyCard c) =>
      out.length >= maxRun && out.sublist(out.length - maxRun).every((x) => x.unitId == c.unitId);
  while (left.isNotEmpty) {
    final i = left.indexWhere((c) => !wouldRepeat(c));
    out.add(left.removeAt(i < 0 ? 0 : i));
  }
  return out;
}

int dueCount(List<StudyCard> cards, {required DateTime now}) =>
    cards.where((c) => !c.isNew && !c.due.isAfter(now)).length;

int newCount(List<StudyCard> cards) => cards.where((c) => c.isNew).length;

/// نسبة الاستذكار = المراجعات الصحيحة ÷ كل المراجعات، على نافذة الأيام في
/// الإعدادات. null إذا لم تكن هناك مراجعات.
double? recallRate(List<ReviewRecord> logs, {required DateTime now, required MemoryConfig config}) {
  final from = now.subtract(Duration(days: config.recallWindowDays));
  final window = logs.where((l) => l.reviewedAt.isAfter(from)).toList();
  if (window.isEmpty) return null;
  return window.where((l) => l.rating.value >= config.passingRating).length / window.length;
}

/// كم بطاقة جديدة بدأت في اليوم نفسه (بتوقيت الجهاز)، لحساب الحد اليومي.
int newIntroducedOn(List<ReviewRecord> logs, {required DateTime day}) {
  final d = day.toLocal();
  return logs.where((l) {
    final t = l.reviewedAt.toLocal();
    return l.wasNew && t.year == d.year && t.month == d.month && t.day == d.day;
  }).length;
}
