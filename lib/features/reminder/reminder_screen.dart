import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';

typedef ReminderConfig = ({String baseUrl, String dir, int stepMinutes});

final reminderConfigProvider = FutureProvider<ReminderConfig>((ref) async {
  final j =
      jsonDecode(await ref.read(assetReaderProvider)('assets/config/reminder.config.json')) as Map<String, dynamic>;
  return (baseUrl: j['baseUrl'] as String, dir: j['dir'] as String, stepMinutes: j['stepMinutes'] as int);
});

const _timeKey = 'reminderTime';

/// الوقت الذي أُضيف تذكيره إلى التقويم آخر مرة (للعرض فقط؛ التذكير نفسه في التقويم).
final reminderTimeProvider = FutureProvider<TimeOfDay?>((ref) async {
  final db = ref.watch(databaseProvider);
  final key = learnerKey(_timeKey, await ref.watch(learnerIdProvider.future));
  final row = await (db.select(db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
  final parts = row?.value.split(':');
  return parts == null ? null : TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
});

String _hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// تذكير يومي في تقويم الجهاز: يعمل دون خادم ولا إشعارات من التطبيق.
class ReminderScreen extends ConsumerStatefulWidget {
  const ReminderScreen({super.key});

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  TimeOfDay? _picked;

  TimeOfDay _rounded(TimeOfDay t, int step) {
    final m = ((t.hour * 60 + t.minute) / step).round() * step % (24 * 60);
    return TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }

  Future<void> _add(ReminderConfig c, TimeOfDay time) async {
    final t = _rounded(time, c.stepMinutes);
    final name = '${c.dir}${t.hour.toString().padLeft(2, '0')}-${t.minute.toString().padLeft(2, '0')}.ics';
    // الويب: بجانب الصفحة نفسها؛ التطبيق المثبّت: من الموقع.
    final url = kIsWeb ? Uri.base.resolve(name) : Uri.parse(c.baseUrl).resolve(name);
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.reminderFailed)));
      return;
    }
    final db = ref.read(databaseProvider);
    final key = learnerKey(_timeKey, await ref.read(learnerIdProvider.future));
    await db.into(db.appSettings).insertOnConflictUpdate(SettingRow(key: key, value: _hhmm(t)));
    ref.invalidate(reminderTimeProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = ref.watch(reminderConfigProvider).value;
    final saved = ref.watch(reminderTimeProvider).value;
    final time = _picked ?? saved ?? const TimeOfDay(hour: 20, minute: 0);
    return Scaffold(
      appBar: AppBar(title: const Text(S.reminderTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(S.reminderIntro),
              const SizedBox(height: 8),
              if (saved != null) Text(S.reminderCurrent(_hhmm(saved)), style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: time);
                  if (t != null) setState(() => _picked = t);
                },
                icon: const Icon(Icons.schedule_rounded),
                label: Text(S.reminderAt(_hhmm(config == null ? time : _rounded(time, config.stepMinutes)))),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: config == null ? null : () => _add(config, time),
                icon: const Icon(Icons.event_available_rounded),
                label: const Text(S.reminderAdd),
              ),
              const SizedBox(height: 20),
              for (final (i, step) in S.reminderSteps.indexed) Text('${i + 1}. $step'),
            ],
          ),
        ),
      ),
    );
  }
}
