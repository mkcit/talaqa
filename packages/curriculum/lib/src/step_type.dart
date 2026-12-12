/// أنواع خطوات الجلسة اليومية. كل نوع يحتاج شاشة في التطبيق، لذلك القائمة في
/// الكود لا في ملف القواعد.
enum StepType {
  srsWarmup('srs_warmup', 'إحماء الذاكرة'),
  comprehensibleInput('comprehensible_input', 'مدخل مفهوم'),
  noticing('noticing', 'ملاحظة'),
  shadowing('shadowing', 'محاكاة صوتية'),
  guidedProduction('guided_production', 'إنتاج موجّه'),
  freeConversation('free_conversation', 'محادثة حرة'),
  fluency432('fluency_432', 'تمرين 4/3/2'),
  finalTask('final_task', 'المهمة الختامية'),
  reflection('reflection', 'تأمل');

  const StepType(this.key, this.labelAr);
  final String key;
  final String labelAr;

  static StepType? tryParse(String key) {
    for (final t in StepType.values) {
      if (t.key == key) return t;
    }
    return null;
  }
}
