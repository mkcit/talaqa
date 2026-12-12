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
  stdout.writeln(const JsonEncoder.withIndent(' ').convert(out));
}
