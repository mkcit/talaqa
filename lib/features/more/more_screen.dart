import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../audio/speed_control.dart';

import '../../core/ui/strings.dart';
import '../system_check/system_check_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text(S.navMore)),
        body: ListView(children: [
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
