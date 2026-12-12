import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  final cfg = loadRealConfig();
  FluencyMetrics run(List<TimedWord> words) => extractFluencyMetrics(
        words,
        pauseThresholdSec: cfg.fluency.pauseThresholdSec,
        fillers: cfg.fluency.fillers,
        l1Intrusions: cfg.fluency.l1Intrusions,
      );

  test('مثال كامل: توقفان، كلمة تردد، مقطعان متصلان', () {
    final m = run(const [
      TimedWord(' I', 0.0, 0.2),
      TimedWord('live', 0.25, 0.5),
      TimedWord('in', 0.55, 0.7),
      TimedWord('Nuseirat.', 0.75, 1.3),
      // فجوة 0.9 ث = توقف 1
      TimedWord('uh', 2.2, 2.4),
      // فجوة 0.5 ث = توقف 2
      TimedWord('I', 2.9, 3.0),
      TimedWord('work', 3.05, 3.3),
      TimedWord('as', 3.35, 3.45),
      TimedWord('a', 3.5, 3.55),
      TimedWord('teacher.', 3.6, 4.2),
    ]);
    expect(m.wordCount, 9);
    expect(m.fillerCount, 1);
    expect(m.l1IntrusionCount, 0);
    expect(m.pauseCount, 2);
    expect(m.runCount, 2);
    expect(m.meanLengthOfRun, 4.5);
    expect(m.speechDurationSec, closeTo(4.2, 1e-9));
    expect(m.wpm, closeTo(9 / (4.2 / 60), 1e-9));
    expect(m.pausesPerMin, closeTo(2 / (4.2 / 60), 1e-9));
  });

  test('الصمت قبل أول كلمة وبعد آخرها لا يُحسب', () {
    final m = run(const [
      TimedWord('Hello', 3.0, 3.5),
      TimedWord('there', 3.6, 4.0),
    ]);
    expect(m.speechDurationSec, closeTo(1.0, 1e-9));
    expect(m.wpm, closeTo(120, 1e-9));
    expect(m.pauseCount, 0);
  });

  test('الكلمات العربية المقحمة تُعدّ منفصلة، والترقيم وحده يُحذف', () {
    final m = run(const [
      TimedWord('I', 0.0, 0.2),
      TimedWord('يعني', 0.3, 0.6),
      TimedWord(',', 0.6, 0.6),
      TimedWord('مرحبا', 0.7, 1.0),
      TimedWord('like', 1.1, 1.4),
      TimedWord('it', 1.5, 1.8),
    ]);
    expect(m.wordCount, 3);
    expect(m.l1IntrusionCount, 2);
    expect(m.runCount, 1);
  });

  test('ترتيب الكلمات لا يهم ونهاية أطول كلمة تحدد المدة', () {
    final m = run(const [
      TimedWord('b', 1.0, 3.0),
      TimedWord('a', 0.0, 0.9),
    ]);
    expect(m.speechDurationSec, 3.0);
    expect(m.pauseCount, 0);
  });

  test('قائمة فارغة أو تردد فقط', () {
    expect(run(const []).wordCount, 0);
    final m = run(const [TimedWord('um', 0.0, 0.5)]);
    expect(m.wordCount, 0);
    expect(m.fillerCount, 1);
    expect(m.meanLengthOfRun, 0);
  });

  test('كلمة بلا مدة لا تقسم على صفر', () {
    final m = run(const [TimedWord('ok', 1.0, 1.0)]);
    expect(m.wordCount, 1);
    expect(m.wpm, 0);
    expect(m.pausesPerMin, 0);
  });

  test('normalizeToken', () {
    expect(normalizeToken('  "Hello," '), 'hello');
    expect(normalizeToken("don't"), "don't");
    expect(normalizeToken('...'), '');
  });
}
