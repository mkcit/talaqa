import 'package:curriculum/curriculum.dart';

import 'config.dart';

final _placeholder = RegExp(r'\{(\w+)\}');

/// يملأ {اسم} في القالب. أي مكان بلا قيمة خطأ، حتى لا يصل إلى Claude نص ناقص.
String fillTemplate(String template, Map<String, String> values) {
  return template.replaceAllMapped(_placeholder, (m) {
    final v = values[m[1]];
    if (v == null) throw ArgumentError('القالب يحتاج قيمة "${m[1]}"');
    return v;
  });
}

/// نص تعليمات شريك المحادثة جاهزاً للنسخ إلى Claude (الوضع اليدوي).
String partnerPrompt({
  required String template,
  required Scenario scenario,
  required Unit unit,
  required String stageCode,
  required SessionConfig config,
}) {
  final chunks = [
    for (final id in scenario.targetChunkIds)
      if (unit.chunk(id) case final c?) c.textEn,
    // عبارات من وحدات سابقة: يستدرجها الشريك أيضاً حتى تعود في سياق جديد.
    for (final r in scenario.recycled) r.textEn,
  ];
  return fillTemplate(template, {
    'persona': scenario.persona,
    'setting': scenario.settingAr,
    'stageCode': stageCode,
    'maxWords': '${config.partnerMaxWordsFor(stageCode)}',
    'targetChunks': chunks.join(' · '),
    'maxTurns': '${scenario.maxTurns}',
  });
}
