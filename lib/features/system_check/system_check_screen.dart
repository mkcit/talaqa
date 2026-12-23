import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import 'worked_example.dart';

final _eventCountProvider = FutureProvider<int>((ref) async {
  await ref.watch(learnerIdProvider.future);
  return ref.watch(eventLogProvider).count();
});

/// فحص معايير قبول المرحلة 0 على الجهاز نفسه.
class SystemCheckScreen extends ConsumerWidget {
  const SystemCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(platformServicesProvider);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final config = ref.watch(assessmentConfigProvider);
    final content = ref.watch(contentStatusProvider);
    final events = ref.watch(_eventCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(S.systemCheck)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        _Section(
          title: S.checkPlatform,
          ok: rtl,
          lines: ['${platform.platformLabelAr} · الاتجاه: ${rtl ? 'من اليمين لليسار' : 'من اليسار لليمين'}'],
        ),
        _async(config, S.checkConfig, (c) => _Section(
              title: S.checkConfig,
              ok: true,
              lines: ['الإصدار ${c.version} · ${c.metrics.length} مؤشراً · 6 أبعاد'],
            )),
        _async(content, S.checkContent, (c) => _Section(
              title: S.checkContent,
              ok: c.isValid,
              lines: [
                if (c.stage != null)
                  '${c.units.length} من ${c.stage!.units.length} وحدات مكتوبة في المستوى ${S.level(c.stage!.code)}',
                for (final u in c.units)
                  'وحدة "${u.topicAr}": ${u.chunks.length} عبارة، ${u.lessons.length} جلسات',
                'أخطاء: ${c.errors.length} · تحذيرات: ${c.warnings.length}',
                ...c.errors,
              ],
            )),
        _async(events, S.checkDatabase, (n) => _Section(
              title: S.checkDatabase,
              ok: true,
              lines: ['عدد الأحداث في السجل: $n'],
              action: TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text(S.addTestEvent),
                onPressed: () async {
                  final learner = await ref.read(learnerIdProvider.future);
                  await ref.read(eventLogProvider).append(
                    learnerId: learner,
                    type: 'system_check',
                    payload: {'platform': platform.platformLabelAr},
                  );
                  ref.invalidate(_eventCountProvider);
                },
              ),
            )),
        _async(config, S.checkEngine, (c) {
          final lines = runWorkedExample(c);
          return _Section(
            title: S.checkEngine,
            ok: lines.every((l) => l.matches),
            lines: [
              for (final l in lines)
                '${l.matches ? '✓' : '×'} ${l.labelAr}: ${l.computed.toStringAsFixed(2)}'
                    ' (المتوقع ${l.expected.toStringAsFixed(2)})',
            ],
          );
        }),
      ]),
    );
  }

  Widget _async<T>(AsyncValue<T> value, String title, Widget Function(T) data) => switch (value) {
        AsyncData(:final value) => data(value),
        AsyncError(:final error) => _Section(title: title, ok: false, lines: ['$error']),
        _ => _Section(title: title, ok: null, lines: const [S.loading]),
      };
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.ok, required this.lines, this.action});

  final String title;

  /// null أثناء التحميل.
  final bool? ok;
  final List<String> lines;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color, label) = switch (ok) {
      true => (Icons.check_circle, scheme.primary, S.ok),
      false => (Icons.error, scheme.error, S.failed),
      null => (Icons.hourglass_empty, scheme.outline, S.loading),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            Text(label, style: TextStyle(color: color)),
          ]),
          const SizedBox(height: 8),
          for (final l in lines) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l)),
          ?action,
        ]),
      ),
    );
  }
}
