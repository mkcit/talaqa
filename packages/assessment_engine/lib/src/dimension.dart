/// أبعاد التقييم الستة المستمدة من الجوانب النوعية للكلام في CEFR.
enum Dimension {
  fluency('fluency', 'الطلاقة'),
  accuracy('accuracy', 'الدقة'),
  range('range', 'الثروة اللغوية'),
  interaction('interaction', 'التفاعل'),
  coherence('coherence', 'التماسك'),
  phonology('phonology', 'النطق');

  const Dimension(this.key, this.labelAr);

  /// المفتاح كما يظهر في ملف الإعدادات ومخرجات المقيّم.
  final String key;

  /// الاسم الذي يراه المتعلم.
  final String labelAr;

  static Dimension fromKey(String key) {
    for (final d in Dimension.values) {
      if (d.key == key) return d;
    }
    throw FormatException('بُعد غير معروف: "$key"');
  }
}
