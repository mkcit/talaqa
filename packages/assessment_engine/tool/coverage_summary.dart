// يقرأ coverage/lcov.info ويطبع نسبة تغطية الأسطر لكل ملف وللمجموع،
// ويفشل إذا قلّت النسبة عن الحد المطلوب.
//
//   dart run tool/coverage_summary.dart coverage/lcov.info 90
import 'dart:io';

void main(List<String> args) {
  final path = args.isNotEmpty ? args[0] : 'coverage/lcov.info';
  final minPercent = args.length > 1 ? double.parse(args[1]) : 0.0;

  final perFile = <String, List<int>>{}; // [found, hit]
  String? current;
  for (final line in File(path).readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3);
      perFile.putIfAbsent(current, () => [0, 0]);
    } else if (line.startsWith('DA:') && current != null) {
      final hits = int.parse(line.substring(3).split(',')[1]);
      perFile[current]![0]++;
      if (hits > 0) perFile[current]![1]++;
    }
  }

  var found = 0;
  var hit = 0;
  for (final e in perFile.entries) {
    found += e.value[0];
    hit += e.value[1];
    final pct = e.value[0] == 0 ? 100 : 100 * e.value[1] / e.value[0];
    stdout.writeln('${pct.toStringAsFixed(1).padLeft(6)}%  ${e.key}');
  }
  final total = found == 0 ? 0.0 : 100 * hit / found;
  stdout.writeln('TOTAL ${total.toStringAsFixed(1)}%  ($hit/$found lines)');
  if (total < minPercent) {
    stderr.writeln('Coverage ${total.toStringAsFixed(1)}% is below $minPercent%');
    exit(1);
  }
}
