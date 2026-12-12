/// الخطوة 1: تحويل قيمة مؤشر خام إلى رقم مستوى.
///
/// [thresholds] قيم بداية كل مستوى بالترتيب (A1، A2، B1، B2، C1)، والمستوى
/// الأول رقمه [scaleMin]. إذا وقعت القيمة بين عتبة المستوى k والتالية:
///
///   m = k + (v − T_k) ÷ (T_{k+1} − T_k)
///
/// المعادلة نفسها تصلح حين يكون الأقل أفضل (عتبات متناقصة)، لأن البسط
/// والمقام يصبحان سالبين معاً. النتيجة محصورة بين أول مستوى وآخره.
double toLevelValue(double raw, List<double> thresholds, {required double scaleMin}) {
  if (raw.isNaN || raw.isInfinite) {
    throw ArgumentError.value(raw, 'raw', 'قيمة المؤشر ليست رقماً صالحاً');
  }
  checkThresholds(thresholds);

  final higherIsBetter = thresholds.last > thresholds.first;
  bool reached(double t) => higherIsBetter ? raw >= t : raw <= t;

  final top = thresholds.length - 1;
  final scaleMax = scaleMin + top;
  if (reached(thresholds[top])) return scaleMax;
  if (!reached(thresholds.first)) return scaleMin;

  // ابحث عن أعلى عتبة بلغتها القيمة؛ الحلقة تنتهي دائماً لأن العتبة الأولى بُلغت.
  var i = top - 1;
  while (!reached(thresholds[i])) {
    i--;
  }
  final lo = thresholds[i];
  final hi = thresholds[i + 1];
  return scaleMin + i + (raw - lo) / (hi - lo);
}

/// العتبات يجب أن تكون متزايدة تماماً أو متناقصة تماماً، وإلا انقسم على صفر
/// أو انعكس الاتجاه في منتصف المقياس.
void checkThresholds(List<double> thresholds) {
  if (thresholds.length < 2) {
    throw ArgumentError.value(thresholds, 'thresholds', 'يلزم عتبتان على الأقل');
  }
  final ascending = thresholds[1] > thresholds[0];
  for (var i = 1; i < thresholds.length; i++) {
    final ok = ascending ? thresholds[i] > thresholds[i - 1] : thresholds[i] < thresholds[i - 1];
    if (!ok) {
      throw ArgumentError.value(
          thresholds, 'thresholds', 'العتبات يجب أن تكون متزايدة تماماً أو متناقصة تماماً');
    }
  }
}
