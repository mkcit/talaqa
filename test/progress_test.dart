import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/evaluation/evaluation_store.dart';
import 'package:talaqa/features/progress/charts.dart';
import 'package:talaqa/features/progress/progress_data.dart';
import 'package:talaqa/features/progress/progress_screen.dart';

import 'evaluation_store_test.dart' show resultFor;

final config =
    AssessmentConfig.fromJson(jsonDecode(File('assets/config/assessment.config.json').readAsStringSync()) as Map<String, dynamic>);

DateTime at(int day, [int hour = 10]) => DateTime(2026, 12, day, hour);

DoneEvaluation evaluation(int day) => DoneEvaluation(
      id: 'e$day',
      request: const EvalRequest(
        recordingId: 'r',
        unitId: 'u',
        contextType: 'task',
        stageCode: 'A2.1',
        taskPrompt: 't',
        targetChunks: [],
        rubric: 'r',
        transcript: 'x',
      ),
      result: parseEvaluatorOutput(resultFor('e$day')).results.single,
      recordedAt: at(day),
    );

RecordingRow rec(String id, String type, int day, {double sec = 60, bool audio = true}) =>
    (id: id, contextType: type, durationSec: sec, recordedAt: at(day), hasAudio: audio);

void main() {
  group('تجميع العيّنات بالأيام', () {
    test('المؤشرات بأبعادها، وتقدير المقيّم بمتوسطه، والكلام للثقة', () {
      final days = buildDaySamples(
        metrics: [
          (metricKey: 'shadowingClarityPct', levelValue: 2.0, recordedAt: at(1, 9)),
          (metricKey: 'shadowingClarityPct', levelValue: 3.0, recordedAt: at(1, 21)),
          (metricKey: 'responseLatencySec', levelValue: 2.5, recordedAt: at(2)),
          (metricKey: 'notInConfig', levelValue: 9, recordedAt: at(2)),
        ],
        evaluations: [aiScoreOf(evaluation(2)), aiScoreOf(evaluation(2))],
        recordings: [rec('a', 'shadowing', 1, sec: 30), rec('b', 'task', 2), rec('c', 'card', 2), rec('d', 'conversation', 2, sec: 0)],
        config: config,
      );
      expect(days.map((d) => d.day), [DateTime(2026, 12, 1), DateTime(2026, 12, 2)]);
      expect(days.first.objective[Dimension.phonology], [2.0, 3.0], reason: 'جمل اليوم الواحد عيّنة يوم واحد');
      expect(days.first.speechSamples, 1);
      expect(days.first.speechMinutes, 0.5);
      expect(days.last.objective[Dimension.interaction], [2.5]);
      expect(days.last.ai[Dimension.accuracy], 2.3);
      expect(days.last.speechSamples, 1, reason: 'البطاقات والنص الملصوق بلا مدة لا تُعد كلاماً');
    });

    test('قبل وبعد: أول وآخر كلام حر فيه صوت', () {
      expect(beforeAfter([]), (before: null, after: null));
      final one = beforeAfter([rec('a', 'task', 3)]);
      expect(one.before?.id, 'a');
      expect(one.after, isNull);
      final ba = beforeAfter([rec('z', 'task', 9), rec('s', 'shadowing', 1), rec('n', 'task', 2, audio: false), rec('a', 'fluency_432', 3)]);
      expect(ba.before?.id, 'a');
      expect(ba.after?.id, 'z');
    });
  });

  group('شاشة التقدم', () {
    Future<void> show(WidgetTester tester, List<DaySample> days, {List<RecordingRow> recs = const []}) async {
      tester.view.physicalSize = const Size(500, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final ba = beforeAfter(recs);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: TalaqaApp.localizationsDelegates,
        home: Scaffold(
          body: ProgressView(
            data: ProgressData(
              history: computeLevelHistory(days, config),
              config: config,
              before: ba.before,
              after: ba.after,
              audio: (_) async => null,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    DaySample all(int day, double v) => DaySample(
          day: DateTime(2026, 12, day),
          objective: {for (final d in Dimension.values) d: [v]},
          ai: const {},
          speechSamples: 2,
          speechMinutes: 3,
        );

    testWidgets('بلا بيانات: رسالة البداية', (tester) async {
      await show(tester, const []);
      expect(find.text(S.progressEmpty), findsOneWidget);
    });

    testWidgets('أبعاد ناقصة: ما ينقص وكيف يُستكمل', (tester) async {
      await show(tester, [
        DaySample(day: DateTime(2026, 12, 1), objective: {Dimension.phonology: [2.2]}, ai: const {}, speechSamples: 3, speechMinutes: 1),
      ]);
      expect(find.text(S.levelPending), findsOneWidget);
      expect(find.textContaining('الطلاقة'), findsWidgets);
      expect(find.text('2.20'), findsOneWidget);
      expect(find.byType(RadarChart), findsOneWidget);
      expect(find.text(S.beforeAfterWaiting), findsOneWidget);
    });

    testWidgets('مستوى كامل: الرقم والمرحلة والمنحنى وقبل/بعد', (tester) async {
      await show(tester, [all(1, 2.0), all(2, 2.6), all(3, 2.8)], recs: [rec('a', 'task', 1), rec('b', 'task', 3)]);
      expect(find.text(S.yourLevel), findsOneWidget);
      final shown = computeLevelHistory([all(1, 2.0), all(2, 2.6), all(3, 2.8)], config).latest!.reading!;
      // الرقم الكبير، وكل بُعد بالقيمة نفسها لأن الأبعاد متساوية هنا.
      expect(find.text(shown.value.toStringAsFixed(config.displayDecimals)), findsNWidgets(7));
      expect(find.text(shown.stageCode), findsOneWidget);
      expect(find.byType(LevelCurve), findsOneWidget);
      expect(find.text(S.radarLegend), findsOneWidget);
      expect(find.text(S.before), findsOneWidget);
      expect(find.text(S.after), findsOneWidget);
    });
  });
}
