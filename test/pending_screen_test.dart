import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/evaluation/evaluation_providers.dart';
import 'package:talaqa/features/evaluation/pending_screen.dart';

import 'evaluation_store_test.dart' show resultFor;
import 'support/fake_evaluation_store.dart';

void main() {
  String? clipboard;
  var opened = 0;

  Future<FakeEvaluationStore> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String;
      if (call.method == 'Clipboard.getData') return {'text': clipboard};
      return null;
    });
    final store = FakeEvaluationStore()..add('eabc12345');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        evaluationStoreProvider.overrideWith((ref) async => store),
        evaluatorTemplateProvider.overrideWith((ref) async => 'TEMPLATE {schema}\n{items}'),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: TalaqaApp.localizationsDelegates,
        home: PendingEvaluationsScreen(openClaude: () async => opened++, readClipboardOnResume: false),
      ),
    ));
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('نسخ الطلب المجمّع وفتح Claude', (tester) async {
    final store = await pump(tester);
    expect(find.text('${S.evalWaiting} (1)'), findsOneWidget);
    await tester.tap(find.text(S.evalCopyOpen));
    await tester.pumpAndSettle();
    expect(clipboard, contains('itemId: eabc12345'));
    expect(clipboard, contains('"dimensionEstimates"'));
    expect(store.copied, ['eabc12345']);
    expect(opened, 1);
  });

  testWidgets('لصق خاطئ يُرفض بسبب عربي، والصحيح يُحفظ ويُعرض تقريره', (tester) async {
    final store = await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('eval-paste')), 'شكراً');
    await tester.tap(find.byKey(const ValueKey('eval-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('لم أجد JSON'), findsOneWidget);

    clipboard = resultFor('eabc12345');
    await tester.tap(find.text(S.evalPasteFromClipboard));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('eval-save')));
    await tester.pumpAndSettle();
    expect(store.finished, hasLength(1));
    expect(find.text(S.evalSaved(1, 1)), findsOneWidget);
    expect(find.text(S.evalNone), findsOneWidget);
    expect(find.text(S.evalHistory), findsOneWidget);
    expect(find.text('I live here'), findsOneWidget, reason: 'التقرير مفتوح بعد الحفظ');
    expect(find.text('By the way'), findsOneWidget);
  });
}
