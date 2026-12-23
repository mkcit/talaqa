/// أنواع خطوات الجلسة اليومية. كل نوع يحتاج شاشة في التطبيق، لذلك القائمة في
/// الكود لا في ملف القواعد.
enum StepType {
  srsWarmup('srs_warmup', 'راجع عبارات سابقة'),
  comprehensibleInput('comprehensible_input', 'استمع وافهم'),
  noticing('noticing', 'تعلّم العبارات'),
  grammar('grammar', 'افهم القاعدة'),
  shadowing('shadowing', 'ردّد بعد المتحدث'),
  guidedProduction('guided_production', 'أجب بصوتك'),
  freeConversation('free_conversation', 'محادثة'),
  fluency432('fluency_432', 'تكلّم بطلاقة'),
  finalTask('final_task', 'مهمة الوحدة'),
  reflection('reflection', 'كيف كان درسك؟');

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
