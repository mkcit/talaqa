/// صوت من أصوات الجهاز كما يعطيه flutter_tts.
typedef DeviceVoice = ({String name, String locale});

/// يختار أفضل صوت إنجليزي: الأمريكي ثم البريطاني ثم أي إنجليزي، ويستبعد الأصوات
/// الهزلية، ويفضّل الأسماء الدالة على الجودة بترتيب [hints].
/// بدون هذا يأخذ المتصفح أول صوت يبدأ بـ en-US، وهو على الآيفون صوت هزلي
/// (Albert مثلاً)، أو الصوت العربي إن لم تُحمَّل القائمة بعد.
DeviceVoice? pickVoice(List<DeviceVoice> voices, {required List<String> hints, required List<String> excluded}) {
  bool isExcluded(DeviceVoice v) => excluded.any((x) => v.name.toLowerCase().split(RegExp(r'[\s(]')).first == x.toLowerCase());
  int localeRank(String locale) {
    final l = locale.toLowerCase().replaceAll('_', '-');
    if (l.startsWith('en-us')) return 0;
    if (l.startsWith('en-gb')) return 1;
    if (l.startsWith('en')) return 2;
    return -1;
  }

  int hintRank(DeviceVoice v) {
    final n = v.name.toLowerCase();
    for (final (i, h) in hints.indexed) {
      if (n.contains(h.toLowerCase())) return i;
    }
    return hints.length;
  }

  final english = [
    for (final v in voices)
      if (localeRank(v.locale) >= 0 && !isExcluded(v)) v,
  ]..sort((a, b) {
      final byHint = hintRank(a).compareTo(hintRank(b));
      return byHint != 0 ? byHint : localeRank(a.locale).compareTo(localeRank(b.locale));
    });
  return english.firstOrNull;
}
