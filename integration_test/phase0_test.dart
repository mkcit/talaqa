// اختبار على الجهاز الحقيقي (هاتف أندرويد أو ويندوز):
//   flutter test integration_test -d windows
//   flutter test integration_test -d <معرّف الهاتف من flutter devices>
//
// يشغّل التطبيق الحقيقي بقاعدة بياناته الحقيقية وأصوله المضمّنة، ثم يفتح شاشة
// "فحص النظام" ويتأكد أن كل أقسامها سليمة.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talaqa/app.dart';
import 'package:talaqa/core/providers.dart';
import 'package:talaqa/core/ui/strings.dart';
import 'package:talaqa/features/session/session_providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('فحص النظام سليم على هذا الجهاز', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TalaqaApp()),
    );
    await tester.pumpAndSettle();

    // الواجهة عربية والوحدة الأولى محمّلة من الأصول المضمّنة.
    expect(Directionality.of(tester.element(find.text(S.startToday))), TextDirection.rtl);
    await container.read(homeStateProvider.future);
    await tester.pumpAndSettle();
    expect(find.textContaining('«التعارف»'), findsOneWidget);

    // فحص النظام.
    await tester.tap(find.text(S.navMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.systemCheck));
    await tester.pumpAndSettle();

    final before = await container.read(eventLogProvider).count();
    await tester.tap(find.text(S.addTestEvent));
    await tester.pumpAndSettle();
    expect(await container.read(eventLogProvider).count(), before + 1);

    expect(find.text(S.failed), findsNothing);
    expect(find.text(S.ok), findsNWidgets(5));
    expect(find.textContaining('×'), findsNothing);
  });

  testWidgets('جلسة تبدأ وتُغلق ثم تُستأنف من خطوتها', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const TalaqaApp()));
    await container.read(homeStateProvider.future);
    await tester.pumpAndSettle();

    final start = find.textContaining(S.startToday);
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start);
    } else {
      await tester.tap(find.textContaining(S.resumeSession));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(S.next));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(S.closeSession));
    await tester.pumpAndSettle();

    await container.read(homeStateProvider.future);
    await tester.pumpAndSettle();
    expect(find.textContaining(S.resumeSession), findsOneWidget);
  });
}
