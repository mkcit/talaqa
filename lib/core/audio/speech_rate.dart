import 'package:flutter/foundation.dart';

/// سرعة الصوت التي اختارها المتعلم، مضروبة في سرعة المرحلة (1 = سرعة المرحلة).
/// تُقرأ عند كل تشغيل، فيظهر أثر التغيير في المقطع التالي مباشرة.
class SpeechRate extends ValueNotifier<double> {
  SpeechRate(double value, {required this.min, required this.max, required this.step, required this.save})
      : super(_fit(value, min, max, step));

  final double min;
  final double max;
  final double step;
  final Future<void> Function(double) save;

  static double _fit(double v, double min, double max, double step) {
    if (!v.isFinite) return 1.0;
    final stepped = (v / step).round() * step;
    return double.parse(stepped.clamp(min, max).toStringAsFixed(2));
  }

  /// يضبط السرعة ضمن الحدود وبخطوات ثابتة، ويحفظها.
  Future<void> set(double v) async {
    value = _fit(v, min, max, step);
    await save(value);
  }

  /// سرعة الكلام بالكلمات في الدقيقة بعد الضبط.
  int wpm(double stageWpm) => (stageWpm * value).round();
}
