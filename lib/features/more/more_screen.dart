import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/providers.dart';
import '../../core/platform/web_env.dart';
import '../audio/audio_packs_screen.dart';
import '../backup/backup_screen.dart';
import '../install/install_screen.dart';
import '../reminder/reminder_screen.dart';
import '../audio/speed_control.dart';
import '../stages/stage_picker.dart';

import '../../core/ui/strings.dart';
import '../system_check/system_check_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text(S.navMore)),
        body: ListView(children: [
          if (!platformEnv.isInstalled)
            ListTile(
              leading: const Icon(Icons.install_mobile_rounded),
              title: const Text(S.installTitle),
              subtitle: const Text(S.installSubtitle),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InstallScreen())),
            ),
          ListTile(
            leading: const Icon(Icons.cloud_sync_outlined),
            title: const Text(S.backupTitle),
            subtitle: const Text(S.backupSubtitle),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text(S.reminderTitle),
            subtitle: Text(switch (ref.watch(reminderTimeProvider).value) {
              final t? => S.reminderCurrent('${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'),
              null => S.reminderSubtitle,
            }),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReminderScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.stairs_outlined),
            title: const Text(S.stageTitle),
            subtitle: Text(switch ((ref.watch(availableStagesProvider).value, ref.watch(currentStageIdProvider).value)) {
              (final all?, final id?) => [for (final s in all) if (s.id == id) '${S.level(s.code)} · ${s.titleAr}'].firstOrNull ?? '',
              _ => '',
            }),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StagePickerScreen())),
          ),
          // على الويب يُجلب كل مقطع عند تشغيله، فلا حزم تُدار.
          if (ref.watch(audioPackStoreProvider).value case final store? when !store.streams)
            ListTile(
              leading: const Icon(Icons.download_for_offline_outlined),
              title: const Text(S.audioPacks),
              subtitle: const Text(S.audioPacksSubtitle),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AudioPacksScreen())),
            ),
          if (ref.watch(audioDepsProvider).value case final audio?)
            ListTile(
              leading: const Icon(Icons.speed_rounded),
              title: const Text(S.speechSpeed),
              subtitle: const Text(S.speechSpeedSubtitle),
              trailing: SpeedButton(audio: audio),
              onTap: () => showSpeedSheet(context, audio),
            ),
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: const Text(S.systemCheck),
            subtitle: const Text(S.systemCheckSubtitle),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SystemCheckScreen()),
            ),
          ),
        ]),
      );
}
