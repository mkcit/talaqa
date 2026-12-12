import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/memory/memory_providers.dart';
import 'package:talaqa/features/memory/review_view.dart';

import 'support/fake_card_store.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final config = MemoryConfig.fromJson(_read('assets/config/memory.config.json'));
final now = DateTime.utc(2026, 12, 12, 9);

List<StudyCard> noticed(String n, [String? sentence]) =>
    cardsForNoticedChunk(unit.chunk('a2_1.u01.c$n')!, unitId: unit.id, personalSentence: sentence, now: now);

Future<FakeCardStore> _pump(WidgetTester tester, List<StudyCard> cards, {int limit = 50}) async {
  tester.view.physicalSize = const Size(420, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = FakeCardStore(cards);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: TalaqaApp.localizationsDelegates,
    home: Scaffold(
      body: ListView(children: [
        ReviewSessionView(
          deps: MemoryDeps(store: store, config: config, scheduler: MemoryScheduler(config, fuzz: false)),
          stageCode: 'A2.1',
          limit: limit,
          now: () => now,
        ),
      ]),
    ),
  ));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('بلا بطاقات: رسالة توضح من أين تأتي', (tester) async {
    await _pump(tester, const []);
    expect(find.text(S.noReviewsNow), findsOneWidget);
  });

  testWidgets('بطاقة إنتاج: المعنى العربي، ثم التلميح، ثم الإجابة والتقييم بفواصلها', (tester) async {
    final store = await _pump(tester, [noticed('05', 'I live in Gaza.').first]);
    expect(find.text('أسكن في ...'), findsOneWidget);
    expect(find.text(S.sayInEnglish), findsOneWidget);
    expect(find.text(S.reviewProgress(1, 1)), findsOneWidget);

    await tester.tap(find.text(S.showHint));
    await tester.pump();
    expect(find.text('_____ Gaza.'), findsOneWidget);

    await tester.tap(find.text(S.showAnswer));
    await tester.pump();
    expect(find.text('I live in ...'), findsOneWidget);
    expect(find.text('I live in Gaza.'), findsOneWidget, reason: 'الجملة الشخصية مكتملة بعد الإظهار');
    for (final r in Rating.values) {
      expect(find.text(r.labelAr), findsOneWidget);
    }
    expect(find.text(S.minutes(1)), findsOneWidget, reason: 'نسيت: بعد دقيقة');
    expect(find.text(S.minutes(10)), findsOneWidget, reason: 'جيد: بعد 10 دقائق');

    await tester.tap(find.text(Rating.good.labelAr));
    await tester.pumpAndSettle();
    expect(find.text(S.reviewsDone(1)), findsOneWidget);
    expect(store.logs.single.rating, Rating.good);
    expect(store.logs.single.wasNew, isTrue);
    expect(store.cards.values.single.isNew, isFalse);
  });

  testWidgets('"نسيت" تعيد البطاقة إلى آخر الطابور في الجلسة نفسها', (tester) async {
    final store = await _pump(tester, [noticed('03').first]);
    await tester.tap(find.text(S.showAnswer));
    await tester.pump();
    await tester.tap(find.text(Rating.again.labelAr));
    await tester.pumpAndSettle();
    expect(find.text(S.reviewProgress(2, 2)), findsOneWidget);
    expect(find.text('اسمي ...'), findsOneWidget);
    expect(store.logs.length, 1);
  });

  testWidgets('أنواع البطاقات الأخرى: تعرّف وإكمال وتصحيح', (tester) async {
    final cards = [
      cardForTappedChunk(unit.chunk('a2_1.u01.c06')!, unitId: unit.id, now: now),
      noticed('05', 'I live in Gaza.')[1],
      cardForError(errorId: 'e1', unitId: 'u2', original: 'She work here.', correction: 'She works here.', explanationAr: 'مع she نضيف s.', now: now),
    ];
    await _pump(tester, cards);
    final seen = <String>[];
    for (var i = 0; i < 3; i++) {
      if (find.text(S.whatDoesItMean).evaluate().isNotEmpty) seen.add('recognize');
      if (find.text(S.completeSentence).evaluate().isNotEmpty) seen.add('cloze');
      if (find.text(S.fixSentence).evaluate().isNotEmpty) seen.add('fix');
      await tester.tap(find.text(S.showAnswer));
      await tester.pump();
      if (seen.last == 'fix') expect(find.text('مع she نضيف s.'), findsOneWidget);
      if (seen.last == 'recognize') expect(find.text('من أين أنت؟'), findsOneWidget);
      await tester.tap(find.text(Rating.easy.labelAr));
      await tester.pumpAndSettle();
    }
    expect(seen.toSet(), {'recognize', 'cloze', 'fix'});
  });

  testWidgets('لوحة المفاتيح: المسافة تُظهر الإجابة و3 تقيّم "جيد"', (tester) async {
    final store = await _pump(tester, [noticed('05').first]);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pump();
    expect(store.logs, isEmpty, reason: 'لا تقييم قبل إظهار الإجابة');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text(S.howWasIt), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(store.logs.single.rating, Rating.good);
  });

  testWidgets('حد البطاقات الجديدة اليومي: 10 في A2', (tester) async {
    final cards = [
      for (final n in ['01', '03', '04', '05', '06', '07', '08']) ...noticed(n),
    ];
    expect(cards.length, greaterThan(10));
    await _pump(tester, cards);
    expect(find.text(S.reviewProgress(1, 10)), findsOneWidget);
  });

  testWidgets('حد وقت الخطوة يقصّ الطابور', (tester) async {
    await _pump(tester, [...noticed('01'), ...noticed('03')], limit: 3);
    expect(find.text(S.reviewProgress(1, 3)), findsOneWidget);
  });

  test('صيغ الفواصل بالعربية', () {
    expect(S.interval(const Duration(seconds: 20)), 'دقيقة');
    expect(S.interval(const Duration(minutes: 10)), '10 دقائق');
    expect(S.interval(const Duration(hours: 2)), 'ساعتان');
    expect(S.interval(const Duration(hours: 13)), '13 ساعة');
    expect(S.interval(const Duration(days: 1)), 'يوم');
    expect(S.interval(const Duration(days: 5)), '5 أيام');
    expect(S.interval(const Duration(days: 21)), '21 يوماً');
    expect(S.hours(1), 'ساعة');
    expect(S.hours(5), '5 ساعات');
    expect(S.days(2), 'يومان');
  });
}
