import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talaqa/app.dart';
import 'package:session_engine/session_engine.dart';
import 'package:talaqa/core/audio/audio_providers.dart';
import 'package:talaqa/core/providers.dart';
import 'package:talaqa/features/evaluation/evaluation_providers.dart';
import 'package:talaqa/features/progress/progress_screen.dart';
import 'package:talaqa/features/placement/placement_providers.dart';
import 'package:assessment_engine/assessment_engine.dart' show LevelHistory;
import 'package:talaqa/features/memory/memory_providers.dart';
import 'package:talaqa/features/session/session_providers.dart';
import 'package:talaqa/features/session/session_store.dart';
import 'package:talaqa/core/ui/strings.dart';

import 'support/fake_audio.dart';
import 'support/fake_evaluation_store.dart';
import 'support/fake_card_store.dart';
import 'support/fake_session_store.dart';

Future<void> _pumpAt(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: TalaqaApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('الواجهة عربية من اليمين لليسار', (tester) async {
    await _pumpAt(tester, const Size(400, 800));
    final ctx = tester.element(find.text(S.startToday));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(Localizations.localeOf(ctx).languageCode, 'ar');
  });

  testWidgets('الهاتف: شريط تنقل سفلي، وزر جلسة اليوم ظاهر', (tester) async {
    await _pumpAt(tester, const Size(400, 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text(S.startToday), findsOneWidget);
    expect(find.text(S.minimumSession), findsOneWidget);
  });

  testWidgets('الحاسوب: شريط جانبي على اليمين', (tester) async {
    await _pumpAt(tester, const Size(1280, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final rail = tester.getRect(find.byType(NavigationRail));
    expect(rail.right, 1280, reason: 'في RTL يبدأ الصف من اليمين');
  });

  /// البيانات المحمّلة مسبقاً جاءت من خارج الزمن الوهمي للاختبار، فما ينتظرها
  /// يكتمل بالزمن الحقيقي: مهلة قصيرة حقيقية ثم استقرار الإطارات.
  Future<void> settleReal(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
  }

  Future<FakeSessionStore> pumpHome(WidgetTester tester, FakeSessionStore store) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      assetReaderProvider.overrideWithValue((path) => File(path).readAsString()),
      sessionStoreProvider.overrideWith((ref) async => store),
      cardStoreProvider.overrideWith((ref) async => FakeCardStore()),
      audioDepsProvider.overrideWith((ref) async => FakeAudio().deps),
      evaluationStoreProvider.overrideWith((ref) async => FakeEvaluationStore()),
      placementResultProvider.overrideWith((ref) async => null),
      progressProvider.overrideWith((ref) async => ProgressData(
            history: const LevelHistory([]),
            config: await ref.watch(assessmentConfigProvider.future),
            before: null,
            after: null,
            audio: (_) async => null,
          )),
      evaluationDepsProvider.overrideWith(
          (ref) async => EvaluationDeps(store: FakeEvaluationStore(), recordings: FakeRecordingStore())),
    ]);
    addTearDown(container.dispose);
    // قراءة الملفات عملية حقيقية، فتبدأ وتُنتظر خارج الزمن الوهمي للاختبار.
    await tester.runAsync(() => container.read(homeStateProvider.future));
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const TalaqaApp()));
    await settleReal(tester);
    return store;
  }

  testWidgets('الرئيسية تعرض الدرس التالي من المنهج', (tester) async {
    await pumpHome(tester, FakeSessionStore());
    expect(find.text(S.unitLesson('A2.1', 1, 'التعارف', 1, 6, 'تعرّف')), findsOneWidget);
    expect(find.text('${S.startToday} · ${S.minutes(40)}'), findsOneWidget);
    expect(find.text('${SessionMode.minimum.labelAr} · ${S.minutes(10)}'), findsOneWidget);
    expect(find.text(S.reviewCounts(0, 0)), findsOneWidget);
  });

  testWidgets('بعد إنجاز درسين يقترح الثالث', (tester) async {
    await pumpHome(tester, FakeSessionStore(completed: {'a2_1.u01.l1', 'a2_1.u01.l2'}));
    expect(find.text(S.unitLesson('A2.1', 1, 'التعارف', 3, 6, 'تطبيق موجّه')), findsOneWidget);
  });

  testWidgets('جلسة جارية: الزر الكبير يستأنفها من خطوتها', (tester) async {
    final store = FakeSessionStore(
      active: const ActiveSession(
        sessionId: 'old',
        unitId: 'a2_1.u01',
        lessonId: 'a2_1.u01.l1',
        mode: SessionMode.full,
        cursor: SessionCursor(stepIndex: 2, stepElapsedSec: 30, totalElapsedSec: 900),
      ),
    );
    await pumpHome(tester, store);
    expect(find.text('${S.resumeSession} · ${S.stepOf(3, 7)}'), findsOneWidget);
    await tester.tap(find.text('${S.resumeSession} · ${S.stepOf(3, 7)}'));
    await tester.pumpAndSettle();
    expect(find.text(S.stepOf(3, 7)), findsOneWidget);
    expect(find.text(S.noticingHint), findsOneWidget);
    expect(find.text('04:30'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('زر جلسة اليوم يبدأ جلسة جديدة ويفتح خطوتها الأولى', (tester) async {
    final store = await pumpHome(tester, FakeSessionStore());
    await tester.tap(find.text('${S.startToday} · ${S.minutes(40)}'));
    await tester.pumpAndSettle();
    expect(store.types, [SessionEvents.started]);
    expect(find.text(S.stepOf(1, 7)), findsOneWidget);
    await tester.tap(find.byTooltip(S.closeSession));
    await tester.pumpAndSettle();
    expect(store.checkpoints, isNotEmpty, reason: 'الإغلاق يحفظ الموضع');
  });

  testWidgets('التنقل بين الأقسام الأربعة', (tester) async {
    await _pumpAt(tester, const Size(400, 800));
    await tester.tap(find.text(S.navReview));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.widgetWithText(AppBar, S.navReview), findsOneWidget);
    await tester.tap(find.text(S.navProgress));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.widgetWithText(AppBar, S.navProgress), findsOneWidget);
    await tester.tap(find.text(S.navMore));
    await tester.pumpAndSettle();
    expect(find.text(S.systemCheck), findsOneWidget);
  });

  test('تمييز عدد الدقائق بالعربية', () {
    expect(S.minutes(1), 'دقيقة');
    expect(S.minutes(2), 'دقيقتان');
    expect(S.minutes(10), '10 دقائق');
    expect(S.minutes(40), '40 دقيقة');
    expect(S.minutes(103), '103 دقائق');
    expect(S.sessionDuration(38), 'المدة: 38 دقيقة');
  });
}
