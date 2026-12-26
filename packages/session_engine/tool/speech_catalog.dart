// يطبع فهرس المقاطع الصوتية لكل وحدات المحتوى بصيغة JSON، ليولّدها
// tool/tts/generate_audio.py بالصوت العصبي.
// التشغيل من جذر المشروع: dart run packages/session_engine/tool/speech_catalog.dart
import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:session_engine/session_engine.dart';

void main(List<String> args) {
  final root = args.isEmpty ? '.' : args.first;
  final out = <Map<String, Object?>>[];
  // رمز المرحلة (A2.1...) من stage.json، لتختار المولّد سرعة المرحلة.
  final stageCodes = <String, String>{
    for (final f in Directory('$root/assets/content').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('stage.json'))
        (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['id'] as String:
            (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['code'] as String,
  };
  final files = Directory('$root/assets/content').listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    if (!f.path.contains('unit_') || !f.path.endsWith('.json')) continue;
    final unit = Unit.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
    for (final item in speechCatalog(unit)) {
      final code = stageCodes[unit.stageId];
      if (code == null) throw StateError('لا stage.json للمرحلة ${unit.stageId}');
      out.add({...item.toJson(), 'unitId': unit.id, 'stageCode': code});
    }
  }
  out.addAll(kidsCatalog(jsonDecode(File('$root/assets/kids/words.json').readAsStringSync()) as Map<String, dynamic>));
  stdout.writeln(const JsonEncoder.withIndent(' ').convert(out));
}

/// مقاطع شاشة الأطفال: وحدة صوت لكل موضوع (kids.u01...) وواحدة للتشجيع (kids.u00).
/// المفتاح مسبوق بـ«Kids|» حتى لا يستبدل مقطع كلمة مشتركة مع الدروس (milk مثلاً).
List<Map<String, Object?>> kidsCatalog(Map<String, dynamic> j) {
  final out = <String, Map<String, Object?>>{};
  void add(String unit, String text, String kind, {String? spoken}) {
    final key = speechKey(text, speaker: 'Kids');
    out.putIfAbsent(
      key,
      () => {
        ...SpeechItem(key: key, lines: [SpokenLine(spoken ?? text, speaker: 'Kids')], kind: kind).toJson(),
        'unitId': unit,
        'stageCode': 'Pre-A1',
      },
    );
  }

  for (final t in [...(j['praise'] as List).cast<String>(), j['again'] as String, j['done'] as String]) {
    add('kids.u00', t, 'kids_question');
  }
  for (final (i, t) in (j['themes'] as List).cast<Map<String, dynamic>>().indexed) {
    final unit = 'kids.u${'${i + 1}'.padLeft(2, '0')}';
    for (final w in (t['words'] as List).cast<Map<String, dynamic>>()) {
      final en = w['en'] as String;
      // الكلمة المفردة تُنطق جملةً قصيرة بنقطة في آخرها، فتأتي نبرتها طبيعية.
      add(unit, en, 'kids_word', spoken: '${en[0].toUpperCase()}${en.substring(1)}.');
      for (final (k, kind) in [('q', 'kids_question'), ('short', 'kids_sentence'), ('long', 'kids_sentence')]) {
        if (w[k] case final String s) add(unit, s, kind);
      }
    }
  }
  return out.values.toList();
}
