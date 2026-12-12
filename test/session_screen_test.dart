import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:session_engine/session_engine.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/features/memory/memory_providers.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/session/session_screen.dart';
import 'package:talaqa/features/session/session_store.dart';

import 'support/fake_card_store.dart';
import 'support/fake_session_store.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final config = SessionConfig.fromJson(_read('assets/config/session.config.json'));
final template = File('assets/prompts/partner.txt').readAsStringSync();
final memoryConfig = MemoryConfig.fromJson(_read('assets/config/memory.config.json'));
late FakeCardStore cardStore;

Future<FakeSessionStore> _pump(WidgetTester tester, {int lesson = 0, SessionMode mode = SessionMode.full}) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = FakeSessionStore();
  cardStore = FakeCardStore();
  final l = unit.lessons[lesson];
  final plan = planSession(unit: unit, lesson: l, mode: mode, config: config);
  final session = await store.start(plan);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: TalaqaApp.localizationsDelegates,
    home: SessionScreen(
      store: store,
      unit: unit,
      lesson: l,
      plan: plan,
      session: session,
      stageCode: 'A2.1',
      config: config,
      partnerTemplate: template,
      memory: MemoryDeps(store: cardStore, config: memoryConfig, scheduler: MemoryScheduler(memoryConfig, fuzz: false)),
      openClaude: () async => claudeOpened++,
    ),
  ));
  await tester.pump();
  return store;
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byType(FilledButton).last);
  await tester.pumpAndSettle();
}

var claudeOpened = 0;

void main() {
  testWidgets('الخطوة الأولى بمؤقتها، والوقت ينقص كل ثانية', (tester) async {
    await _pump(tester);
    expect(find.text(S.stepOf(1, 7)), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text(S.noReviewsNow), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('06:57'), findsOneWidget);
  });

  testWidgets('الموضع يُحفظ كل 5 ثوانٍ', (tester) async {
    final store = await _pump(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(store.checkpoints, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(store.checkpoints.single.stepElapsedSec, 5);
  });

  testWidgets('تجاوز الوقت المقترح يظهر رسالة هادئة ووقتاً زائداً', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 7 * 60 + 2));
    expect(find.text('+00:02'), findsOneWidget);
    expect(find.text(S.timeUp), findsOneWidget);
  });

  testWidgets('المدخل المفهوم: النص يُخفى ويظهر، والعبارة تعرض معناها', (tester) async {
    await _pump(tester);
    await _next(tester);
    expect(find.text('جار جديد'), findsOneWidget);
    await tester.tap(find.text(S.hideTranscript));
    await tester.pump();
    expect(find.text(S.showTranscript), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Where are you from?'));
    await tester.pumpAndSettle();
    expect(find.text('من أين أنت؟'), findsOneWidget);
  });

  testWidgets('جلسة كاملة من البداية للنهاية تحفظ الجمل الشخصية والتأمل', (tester) async {
    final store = await _pump(tester);
    await _next(tester); // إحماء الذاكرة
    await _next(tester); // المدخل المفهوم
    // الملاحظة: جملتان من خمس.
    await tester.enterText(find.byType(TextField).at(0), 'Nice to meet you, Sara.');
    await tester.enterText(find.byType(TextField).at(2), "I'm from Gaza.");
    await _next(tester);
    await _next(tester); // المحاكاة
    await _next(tester); // الإنتاج الموجّه
    await _next(tester); // المحادثة الحرة
    expect(find.text(S.finishSession), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'التعارف');
    await tester.enterText(find.byType(TextField).at(1), 'منذ متى؟');
    await tester.tap(find.widgetWithText(ChoiceChip, '4'));
    await tester.pump();
    await _next(tester);

    expect(find.text(S.sessionDone), findsOneWidget);
    expect(find.text(S.sessionDoneLesson('تعرّف')), findsOneWidget);
    final sentences = [for (final e in store.events) if (e.$1 == SessionEvents.personalSentence) e.$2['text']];
    expect(sentences, ['Nice to meet you, Sara.', "I'm from Gaza."]);
    final reflection = store.events.firstWhere((e) => e.$1 == SessionEvents.reflection).$2;
    expect(reflection, {'whatWorked': 'التعارف', 'missingPhrase': 'منذ متى؟', 'mood': 4});
    expect(store.completed, {'a2_1.u01.l1'});
    // الملاحظة صنعت بطاقتين لكل عبارة من الخمس: إنتاج وإكمال.
    expect(cardStore.cards.length, 10);
    expect(cardStore.cards['a2_1.u01.c01#cloze']!.promptEn, '_____, Sara.');
    expect(cardStore.cards['a2_1.u01.c04#produce']!.hintEn, '_____ Gaza.');
  });

  testWidgets('إضافة عبارة من النص إلى البطاقات، ومرة ثانية لا تكررها', (tester) async {
    await _pump(tester);
    await _next(tester);
    Future<void> add() async {
      await tester.ensureVisible(find.widgetWithText(ActionChip, 'Where are you from?'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Where are you from?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.addToCards));
      await tester.pumpAndSettle();
    }

    await add();
    expect(find.text(S.addedToCards), findsOneWidget);
    expect(cardStore.cards.keys, ['a2_1.u01.c06#recognize']);
    await add();
    expect(find.text(S.alreadyInCards), findsOneWidget);
    expect(cardStore.cards.length, 1);
  });

  testWidgets('المحادثة الحرة: نسخ نص الشريك مكتملاً إلى الحافظة', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final store = await _pump(tester);
    for (var i = 0; i < 5; i++) {
      await _next(tester);
    }
    expect(find.text(S.copyPartner), findsOneWidget);
    await tester.tap(find.text(S.copyPartner));
    await tester.pump();
    expect(copied, contains('Lina'));
    expect(copied, contains('لا يتجاوز 20 كلمة'));
    expect(store.types, contains(SessionEvents.partnerPromptCopied));
    expect(find.text(S.copied), findsOneWidget);
    expect(claudeOpened, 1, reason: 'يُفتح Claude بعد النسخ');
    expect(copied, contains('Ready'), reason: 'تعليمات وضع الصوت');
  });

  testWidgets('جلسة الحد الأدنى: خطوتان، ولا تنقل إلى الدرس التالي', (tester) async {
    final store = await _pump(tester, mode: SessionMode.minimum);
    expect(find.text(S.stepOf(1, 2)), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    await _next(tester);
    expect(find.text("I'm from Nablus, but I live in Gaza now."), findsOneWidget);
    await _next(tester);
    expect(find.text(S.sessionDoneMinimum), findsOneWidget);
    expect(store.completed, isEmpty);
  });

  testWidgets('خطوات 4/3/2 والمهمة الختامية تعرض محتواها', (tester) async {
    await _pump(tester, lesson: 4);
    await _next(tester);
    expect(find.text(S.fluencyRound(1, 4)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, lesson: 5);
    for (var i = 0; i < 5; i++) {
      await _next(tester);
    }
    expect(find.text(S.finalTaskTitle), findsOneWidget);
    expect(find.textContaining('إنجاز المهمة'), findsOneWidget);
  });
}
