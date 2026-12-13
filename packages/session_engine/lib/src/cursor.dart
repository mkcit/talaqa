import 'plan.dart';

/// موضع المتعلم في الجلسة. قيمة ثابتة: كل حركة تعيد موضعاً جديداً.
class SessionCursor {
  const SessionCursor({
    required this.stepIndex,
    required this.stepElapsedSec,
    required this.totalElapsedSec,
    this.isComplete = false,
  });

  factory SessionCursor.start() =>
      const SessionCursor(stepIndex: 0, stepElapsedSec: 0, totalElapsedSec: 0);

  final int stepIndex;
  final int stepElapsedSec;

  /// مجموع الخطوات المنتهية، دون الخطوة الحالية.
  final int totalElapsedSec;
  final bool isComplete;

  SessionCursor tick(int seconds) {
    if (seconds < 0) throw ArgumentError.value(seconds, 'seconds', 'لا يرجع الوقت');
    return SessionCursor(
      stepIndex: stepIndex,
      stepElapsedSec: stepElapsedSec + seconds,
      totalElapsedSec: totalElapsedSec,
      isComplete: isComplete,
    );
  }

  /// الخطوة التالية، أو إنهاء الجلسة بعد آخر خطوة.
  SessionCursor next(SessionPlan plan) {
    if (isComplete) throw StateError('الجلسة انتهت');
    final total = totalElapsedSec + stepElapsedSec;
    if (isLastStep(plan)) {
      return SessionCursor(stepIndex: stepIndex, stepElapsedSec: 0, totalElapsedSec: total, isComplete: true);
    }
    return SessionCursor(stepIndex: stepIndex + 1, stepElapsedSec: 0, totalElapsedSec: total);
  }

  /// الرجوع إلى الخطوة السابقة. الوقت الذي قضاه في الخطوة الحالية يُضاف إلى المجموع،
  /// والخطوة السابقة تبدأ وقتها من جديد.
  SessionCursor previous() {
    if (isComplete) throw StateError('الجلسة انتهت');
    if (stepIndex == 0) return this;
    return SessionCursor(stepIndex: stepIndex - 1, stepElapsedSec: 0, totalElapsedSec: totalElapsedSec + stepElapsedSec);
  }

  bool get isFirstStep => stepIndex == 0;

  bool isLastStep(SessionPlan plan) => stepIndex == plan.steps.length - 1;

  /// الوقت المقترح المتبقي للخطوة الحالية؛ سالب إذا تجاوزه المتعلم.
  int remainingSec(SessionPlan plan) =>
      plan.steps[stepIndex].minutes * Duration.secondsPerMinute - stepElapsedSec;

  bool isOvertime(SessionPlan plan) => remainingSec(plan) < 0;
}
