import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/audio/audio_providers.dart';
import 'package:talaqa/core/audio/audio_services.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/memory/memory_providers.dart';
import 'package:talaqa/features/memory/review_view.dart';
import 'package:talaqa/features/session/step_views.dart';

import 'support/fake_audio.dart';
import 'support/fake_card_store.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final memoryConfig = MemoryConfig.fromJson(_read('assets/config/memory.config.json'));

LessonStep stepOf(String lessonId, StepType type) =>
    unit.lessons.firstWhere((l) => l.id == lessonId).steps.firstWhere((s) => s.type == type);

Future<void> _host(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(480, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: TalaqaApp.localizationsDelegates,
    home: Scaffold(body: ListView(padding: const EdgeInsets.all(12), children: [child])),
  ));
  await tester.pumpAndSettle();
}

Widget _step(
  LessonStep step,
  AudioDeps? audio, {
  Future<void> Function(Scenario, String)? onPasted,
  Future<void> Function(String, Take)? onFinal,
}) =>
    StepView(
      onConversationPasted: onPasted,
      onFinalTaskTake: onFinal,
      step: step,
      unit: unit,
      drafts: SessionDrafts(),
      onCopyPartner: (_) async {},
      onMood: (_) {},
      buildWarmup: () => const SizedBox(),
      onAddChunk: (_) async => '',
      audio: audio,
      contextPrefix: 'a2_1.u01/l',
    );

/// يضغط «سجّل» ثم «أوقف» على أول زر ظاهر.
Future<void> _recordOnce(WidgetTester tester, {int index = 0}) async {
  final start = find.byKey(const ValueKey('take-start')).at(index);
  await tester.ensureVisible(start);
  await tester.tap(start);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('take-stop')));
  await tester.pumpAndSettle();
}

void main() {
  test('نص المحادثة من رد Claude', () {
    expect(extractTranscript('```text\nMe: hi\nYou: hey\n```'), 'Me: hi\nYou: hey');
    expect(extractTranscript('  Me: hi  '), 'Me: hi');
  });

  testWidgets('المحاكاة: الكلمات تُلوَّن بما سُمع، والوضوح يُحفظ مؤشراً', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(heard: 'good morning let me introduce myself'));
    await _host(tester, _step(stepOf('a2_1.u01.l1', StepType.shadowing), a.deps));
    expect(find.text(S.legendMissing), findsOneWidget);

    await tester.tap(find.text(S.listen).first);
    await tester.tap(find.text(S.listenSlow).first);
    expect(a.speaker.spoken.first.$2, isFalse);
    expect(a.speaker.spoken.last.$2, isTrue, reason: 'ببطء');
    final first = a.speaker.spoken.first.$1;

    await _recordOnce(tester);
    final saved = a.store.saved.single;
    expect(saved.contextType, 'shadowing');
    expect(saved.contextId, endsWith('#0'));
    expect(saved.extra['reference'], first);
    expect(saved.metrics['shadowingClarityPct'], greaterThan(50));
    expect(find.textContaining('الوضوح'), findsOneWidget);
    expect(find.text(S.repeat), findsOneWidget, reason: 'الزر يصير «كرّر»');
  });

  testWidgets('زر السرعة بجانب «استمع»: منزلق، وكلمات في الدقيقة، وتجربة، وعودة', (tester) async {
    final a = FakeAudio();
    await _host(tester, _step(stepOf('a2_1.u01.l1', StepType.shadowing), a.deps));
    expect(find.text('×1'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('speed-button')).first);
    await tester.pumpAndSettle();
    expect(find.text(S.speedValue('1', 115)), findsOneWidget);
    await a.rate.set(1.4);
    await tester.pumpAndSettle();
    expect(find.text(S.speedValue('1.4', 161)), findsOneWidget);
    expect(find.text('×1.4'), findsWidgets, reason: 'الأزرار تتحدث فوراً');
    await tester.tap(find.text(S.tryIt));
    expect(a.speaker.spoken.last.$1, audioConfig.rateSampleText);
    await tester.drag(find.byKey(const ValueKey('speed-slider')), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(a.rate.value, audioConfig.rateMin, reason: 'السحب يساراً يبطئ');
    await tester.tap(find.text(S.stageSpeed));
    await tester.pumpAndSettle();
    expect(a.rate.value, 1.0);
    expect(a.savedRates.last, 1.0);
  });

  testWidgets('المحاكاة بلا محرك تعرّف: يُحفظ التسجيل بلا مؤشر وتظهر ملاحظة', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(available: false));
    await _host(tester, _step(stepOf('a2_1.u01.l1', StepType.shadowing), a.deps));
    await _recordOnce(tester);
    expect(a.store.saved.single.metrics, isEmpty);
    expect(find.text(S.noRecognizer), findsOneWidget);
  });

  testWidgets('الإنتاج الموجّه: يُقرأ السؤال ثم يُقاس زمن الاستجابة', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(heard: 'my name is Mohammed', firstWordSec: 2.4));
    final step = stepOf('a2_1.u01.l1', StepType.guidedProduction);
    await _host(tester, _step(step, a.deps));
    await _recordOnce(tester);
    expect(a.speaker.spoken.single.$1, step.prompts.first);
    final saved = a.store.saved.single;
    expect(saved.contextType, 'guided');
    expect(saved.metrics, {'responseLatencySec': 2.4});
    expect(find.text(S.latency('2.4')), findsOneWidget);
    expect(find.text('my name is Mohammed'), findsOneWidget);
  });

  testWidgets('4/3/2: المحاولة الثانية تُفتح بعد الأولى، والحد بالدقائق', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(heard: 'I am from Gaza and I teach computers'));
    await _host(tester, _step(stepOf('a2_1.u01.l5', StepType.fluency432), a.deps));
    expect(find.text(S.roundLocked(2)), findsOneWidget);
    expect(find.byKey(const ValueKey('take-start')), findsOneWidget);
    await _recordOnce(tester);
    expect(a.store.saved.single.extra['round'], 1);
    expect(a.store.saved.single.extra['limitSec'], 240);
    expect(a.store.saved.single.extra['wordCount'], 8);
    expect(find.text(S.roundLocked(2)), findsNothing);
    expect(find.byKey(const ValueKey('take-start')), findsNWidgets(2));
  });

  testWidgets('المهمة الختامية: تسجيل طويل يُحفظ للتقييم لاحقاً', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(heard: 'hello everyone my name is Mohammed'));
    await _host(tester, _step(stepOf('a2_1.u01.l6', StepType.finalTask), a.deps));
    await _recordOnce(tester);
    expect(a.store.saved.single.contextType, 'task');
    expect(a.store.saved.single.contextId, 'a2_1.u01/l/final');
    expect(find.text(S.finalTaskSaved), findsOneWidget);
  });

  testWidgets('المهمة الختامية تُرسل إلى طابور التقييم إن سُمع كلام', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(heard: 'hello everyone'));
    final queued = <String>[];
    await _host(tester, _step(stepOf('a2_1.u01.l6', StepType.finalTask), a.deps, onFinal: (id, t) async => queued.add('$id:${t.transcript}')));
    await _recordOnce(tester);
    expect(queued, ['rec-1:hello everyone']);
    expect(find.text(S.taskQueued), findsOneWidget);
  });

  testWidgets('المحادثة: لصق نصها يحفظه للتقييم', (tester) async {
    final pasted = <String>[];
    await _host(tester, _step(stepOf('a2_1.u01.l1', StepType.freeConversation), null, onPasted: (s, t) async => pasted.add(t)));
    final field = find.byKey(const ValueKey('conversation-paste'));
    await tester.ensureVisible(field);
    await tester.enterText(field, 'Here it is:\n```\nMe: hi\nYou: hello\n```\nGood job!');
    expect(find.text(S.voiceHowTitle), findsOneWidget);
    expect(find.text(S.voiceSteps[2]), findsOneWidget);
    await tester.tap(find.text(S.saveForEvaluation));
    await tester.pumpAndSettle();
    expect(pasted, ['Me: hi\nYou: hello'], reason: 'يؤخذ ما داخل كتلة الكود فقط');
    expect(find.text(S.conversationQueued), findsOneWidget);
  });

  testWidgets('بلا خدمات صوت: الخطوات نص فقط مع ملاحظة', (tester) async {
    await _host(tester, _step(stepOf('a2_1.u01.l1', StepType.shadowing), null));
    expect(find.text(S.audioUnavailable), findsOneWidget);
    expect(find.byKey(const ValueKey('take-start')), findsNothing);
  });

  testWidgets('الميكروفون والتعرّف فشلا: رسالة واضحة وزر إعادة', (tester) async {
    final a = FakeAudio(recognizer: FakeRecognizer(failStart: true), recorder: FakeRecorder(failStart: true));
    await _host(tester, _step(stepOf('a2_1.u01.l6', StepType.finalTask), a.deps));
    await tester.tap(find.byKey(const ValueKey('take-start')));
    await tester.pumpAndSettle();
    expect(find.text(S.micFailed), findsOneWidget);
    expect(find.text(S.retry), findsOneWidget);
    expect(a.store.saved, isEmpty);
  });

  group('بطاقة الإنتاج بالصوت', () {
    final now = DateTime.utc(2026, 12, 12, 9);
    Future<FakeAudio> pumpCard(WidgetTester tester, FakeRecognizer r) async {
      final a = FakeAudio(recognizer: r);
      final cards = cardsForNoticedChunk(unit.chunk('a2_1.u01.c01')!, unitId: unit.id, personalSentence: null, now: now)
          .where((c) => c.type == CardType.produce)
          .toList();
      await _host(
        tester,
        ReviewSessionView(
          deps: MemoryDeps(store: FakeCardStore(cards), config: memoryConfig, scheduler: MemoryScheduler(memoryConfig, fuzz: false)),
          stageCode: 'A2.1',
          limit: 10,
          audio: a.deps,
          now: () => now,
        ),
      );
      return a;
    }

    testWidgets('مطابقة كاملة خلال 3 ثوانٍ: تُكشف الإجابة ويُقترح «سهل»', (tester) async {
      final answer = unit.chunk('a2_1.u01.c01')!.textEn;
      final a = await pumpCard(tester, FakeRecognizer(heard: answer, firstWordSec: 1.2));
      await _recordOnce(tester);
      expect(find.text(S.suggested), findsOneWidget);
      final suggestedButton = find.ancestor(of: find.text(S.suggested), matching: find.byType(OutlinedButton));
      expect(find.descendant(of: suggestedButton, matching: find.text(Rating.easy.labelAr)), findsOneWidget);
      expect(find.text(S.matchPct(100)), findsOneWidget);
      expect(a.store.saved.single.contextType, 'card');
      expect(a.store.saved.single.extra['suggestedRating'], 'easy');
    });

    testWidgets('لا شيء مسموع: يُقترح «نسيت» ويظهر تنبيه', (tester) async {
      await pumpCard(tester, FakeRecognizer(heard: ''));
      await _recordOnce(tester);
      final suggestedButton = find.ancestor(of: find.text(S.suggested), matching: find.byType(OutlinedButton));
      expect(find.descendant(of: suggestedButton, matching: find.text(Rating.again.labelAr)), findsOneWidget);
      expect(find.text(S.heardNothing), findsOneWidget);
    });

    testWidgets('بلا محرك تعرّف: لا اقتراح، والإجابة تُكشف يدوياً', (tester) async {
      await pumpCard(tester, FakeRecognizer(available: false));
      await _recordOnce(tester);
      expect(find.text(S.suggested), findsNothing);
      expect(find.text(S.showAnswer), findsOneWidget);
      expect(find.text(S.noRecognizer), findsOneWidget);
    });
  });
}
