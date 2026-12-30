import 'package:curriculum/curriculum.dart';

import 'config.dart';

enum SessionMode {
  /// الجلسة الكاملة: خطوات الدرس كما هي، وإنهاؤها ينقل إلى الدرس التالي.
  full('full', 'جلسة اليوم'),

  /// جلسة الحد الأدنى: تُحسب يوماً نشطاً، ولا تنقل إلى الدرس التالي.
  minimum('minimum', 'جلسة قصيرة'),

  /// العودة إلى درس أنجزه المتعلم: لا تغيّر درسه الحالي ولا ما أنجزه.
  review('review', 'مراجعة درس');

  const SessionMode(this.key, this.labelAr);
  final String key;
  final String labelAr;

  static SessionMode fromKey(String key) {
    for (final m in SessionMode.values) {
      if (m.key == key) return m;
    }
    throw ArgumentError.value(key, 'key', 'نوع جلسة غير معروف');
  }
}

/// خطة جلسة واحدة. تُشتق دائماً من الدرس ونوع الجلسة والإعدادات، فلا تُحفظ:
/// يكفي حفظ معرّف الدرس ونوع الجلسة لإعادة بنائها عند الاستئناف.
class SessionPlan {
  const SessionPlan({
    required this.unitId,
    required this.lessonId,
    required this.mode,
    required this.steps,
  });

  final String unitId;
  final String lessonId;
  final SessionMode mode;
  final List<LessonStep> steps;

  int get totalMinutes => steps.fold(0, (sum, s) => sum + s.minutes);
}

/// خطوات تخص اليوم لا الدرس (البطاقات المستحقة، وكيف كان درسك): لا معنى لإعادتها عند مراجعة درس قديم.
const _dailyOnly = {StepType.srsWarmup, StepType.reflection};

SessionPlan planSession({
  required Unit unit,
  required Lesson lesson,
  required SessionMode mode,
  required SessionConfig config,
}) {
  final steps = switch (mode) {
    SessionMode.full => lesson.steps,
    SessionMode.review => [
        for (final s in lesson.steps)
          if (!_dailyOnly.contains(s.type)) s,
      ],
    SessionMode.minimum => [
        for (final m in config.minimumSteps)
          LessonStep(type: m.type, minutes: m.minutes, ref: _refFor(m.type, unit, lesson)),
      ],
  };
  return SessionPlan(unitId: unit.id, lessonId: lesson.id, mode: mode, steps: List.unmodifiable(steps));
}

/// خطوات جلسة الحد الأدنى تأخذ محتواها من الدرس نفسه؛ والمحاكاة من أول نص في
/// الوحدة إن لم يكن في الدرس خطوة محاكاة.
String? _refFor(StepType type, Unit unit, Lesson lesson) {
  for (final s in lesson.steps) {
    if (s.type == type && s.ref != null) return s.ref;
  }
  if (type == StepType.shadowing || type == StepType.comprehensibleInput) {
    return unit.inputTexts.first.id;
  }
  return null;
}
