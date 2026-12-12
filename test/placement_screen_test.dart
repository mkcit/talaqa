import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/evaluation/evaluation_providers.dart';
import 'package:talaqa/features/placement/placement_screen.dart';

import 'support/fake_audio.dart';
import 'support/fake_evaluation_store.dart';

void main() {
  final config = PlacementConfig.fromJson(
      jsonDecode(File('assets/config/placement.json').readAsStringSync()) as Map<String, dynamic>);

  testWidgets('المعالج كاملاً: الهدف، 50 كلمة، 3 مهام، النتيجة', (tester) async {
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final audio = FakeAudio(recognizer: FakeRecognizer(heard: 'my name is Mohammed and I live in Nuseirat'));
    final evals = FakeEvaluationStore();
    Map<String, Object?>? result;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: TalaqaApp.localizationsDelegates,
      home: PlacementScreen(
        config: config,
        onComplete: (r) async => result = r,
        audio: audio.deps,
        evaluation: EvaluationDeps(store: evals, recordings: audio.store),
      ),
    ));

    await tester.enterText(find.byType(TextField), 'العمل');
    await tester.tap(find.text(S.minutes(20)));
    await tester.tap(find.text(S.placementStart));
    await tester.pumpAndSettle();

    // يعرف الشريحتين الأوليين فقط، ولا يعرف أي كلمة مخترعة.
    final known = {...config.bands[0], ...config.bands[1]};
    for (final w in config.items) {
      expect(find.text(w), findsOneWidget);
      await tester.tap(find.text(known.contains(w) ? S.iKnow : S.iDontKnow));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text(S.taskOf(1, 3)), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      if (i < 2) {
        await tester.tap(find.byKey(const ValueKey('take-start')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('take-stop')));
        await tester.pumpAndSettle();
        expect(find.text(S.recorded), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('placement-next')));
      await tester.pumpAndSettle();
    }

    expect(find.text(S.placementResult), findsOneWidget);
    expect(find.text(S.vocabEstimate(2000)), findsOneWidget);
    expect(find.text(S.startStage('A2.2')), findsOneWidget);
    expect(find.text(S.unreliable), findsNothing);
    expect(result!['stage'], 'A2.2');
    expect(result!['goal'], 'العمل');
    expect(result!['dailyMinutes'], 20);
    expect(result!['speakingTasks'], ['intro', 'describe']);
    expect(evals.queue.map((q) => q.request.contextType), ['placement', 'placement']);
    expect(evals.queue.first.request.stageCode, 'A2.2');
    expect(audio.store.saved.map((s) => s.contextType), ['placement', 'placement']);
    expect(audio.store.saved.first.contextId, 'placement/intro');
  });
}
