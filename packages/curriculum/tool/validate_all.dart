import 'dart:convert';
import 'dart:io';
import 'package:curriculum/curriculum.dart';
void main(List<String> a) {
  final root = a.first;
  final rules = ContentRules.fromJson(jsonDecode(File('$root/assets/config/content.rules.json').readAsStringSync()));
  for (final d in Directory('$root/assets/content').listSync().whereType<Directory>()) {
    for (final f in d.listSync().whereType<File>().toList()..sort((x, y) => x.path.compareTo(y.path))) {
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final r = f.path.endsWith('stage.json') ? validateStage(j, rules) : validateUnit(j, rules);
      if (r.errors.isNotEmpty) print('${f.path}: ${r.errors.join(' | ')}');
    }
  }
  print('done');
}
