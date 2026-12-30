import 'package:curriculum/curriculum.dart';

/// الدرس الذي تبدأ به الجلسة الكاملة القادمة.
class NextLesson {
  const NextLesson({required this.unit, required this.lesson});
  final Unit unit;
  final Lesson lesson;

  /// ترتيب الدرس داخل وحدته (1 إلى 6).
  int get lessonNumber => unit.lessons.indexOf(lesson) + 1;
  int get lessonCount => unit.lessons.length;
}

/// أول درس لم يُنجز بجلسة كاملة، بترتيب الوحدات في المرحلة ثم ترتيب الدروس.
/// الوحدات التي لم تُكتب أو لم تُحمَّل تُتجاوز. null إذا انتهى المحتوى المكتوب.
NextLesson? nextLesson({
  required Stage stage,
  required Map<String, Unit> units,
  required Set<String> completedLessonIds,
}) {
  for (final ref in stage.units) {
    final unit = units[ref.id];
    if (unit == null) continue;
    for (final lesson in unit.lessons) {
      if (!completedLessonIds.contains(lesson.id)) {
        return NextLesson(unit: unit, lesson: lesson);
      }
    }
  }
  return null;
}

/// أقرب درس منجز قبل [lessonId] بترتيب المرحلة، ليعود إليه المتعلم. null إن لم يوجد.
NextLesson? previousLesson({
  required Stage stage,
  required Map<String, Unit> units,
  required Set<String> completedLessonIds,
  required String lessonId,
}) {
  NextLesson? last;
  for (final ref in stage.units) {
    final unit = units[ref.id];
    if (unit == null) continue;
    for (final lesson in unit.lessons) {
      if (lesson.id == lessonId) return last;
      if (completedLessonIds.contains(lesson.id)) last = NextLesson(unit: unit, lesson: lesson);
    }
  }
  return last;
}
