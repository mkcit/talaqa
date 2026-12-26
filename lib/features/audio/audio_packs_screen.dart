import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_packs.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/audio/speech_manifest.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';

/// يعرض نافذة التنزيل مع التقدّم؛ تُرجع true إن اكتمل.
Future<bool> downloadPackWithProgress(BuildContext context, WidgetRef ref, AudioPack pack) async {
  final store = await ref.read(audioPackStoreProvider.future);
  if (!context.mounted) return false;
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DownloadDialog(store: store, pack: pack),
  );
  ref.invalidate(packStateProvider(pack.stageId));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok == true ? S.packDone : S.packFailed)));
  }
  return ok == true;
}

/// بعد اختيار مرحلة في التطبيق المثبّت: إن لم يكن صوتها منزّلاً، يُعرض تنزيله.
Future<void> offerStagePack(BuildContext context, WidgetRef ref, String stageId, String code) =>
    offerPack(context, ref, stageId, title: S.packAskTitle(code), body: S.packAskBody);

Future<void> offerPack(
  BuildContext context,
  WidgetRef ref,
  String stageId, {
  required String title,
  required String Function(int bytes) body,
}) async {
  final store = await ref.read(audioPackStoreProvider.future);
  if (store.streams) return;
  final info = await ref.read(packStateProvider(stageId).future);
  if (info == null || info.state == PackState.installed || !context.mounted) return;
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body(info.pack.bytes)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(S.packLater)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text(S.packDownload)),
      ],
    ),
  );
  if (yes == true && context.mounted) await downloadPackWithProgress(context, ref, info.pack);
}

class _DownloadDialog extends StatefulWidget {
  const _DownloadDialog({required this.store, required this.pack});
  final AudioPackStore store;
  final AudioPack pack;

  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<_DownloadDialog> {
  int _got = 0;
  int? _total;
  bool _cancel = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    var ok = false;
    try {
      await widget.store.download(
        widget.pack,
        cancelled: () => _cancel,
        onProgress: (got, total) {
          if (mounted) {
            setState(() {
              _got = got;
              _total = total ?? widget.pack.bytes;
            });
          }
        },
      );
      ok = true;
    } catch (_) {
      ok = false;
    }
    if (mounted) Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final total = _total ?? widget.pack.bytes;
    final done = _got >= total && _got > 0;
    return AlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(done ? S.packExtracting : S.packProgress(_got, total)),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: done || _got == 0 ? null : _got / total),
      ]),
      actions: [
        if (!done) TextButton(onPressed: () => _cancel = true, child: const Text(S.packCancel)),
      ],
    );
  }
}

/// شاشة «صوت المراحل»: حالة كل حزمة وحجمها، وتنزيلها أو حذفها.
class AudioPacksScreen extends ConsumerWidget {
  const AudioPacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stages = ref.watch(availableStagesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text(S.audioPacks)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const Text(S.audioPacksHint),
            const SizedBox(height: 12),
            for (final s in [
              for (final s in stages) (id: s.id, name: S.level(s.code)),
              (id: 'kids', name: S.kidsPack),
            ])
              if (ref.watch(packStateProvider(s.id)).value case final info?)
                Card(
                  child: ListTile(
                    title: Text(s.name, textDirection: s.id == 'kids' ? null : TextDirection.ltr, textAlign: TextAlign.start,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${switch (info.state) {
                      PackState.installed => S.packInstalled,
                      PackState.outdated => S.packOutdated,
                      PackState.missing => S.packMissing,
                    }} · ${S.packSize(info.pack.bytes)}'),
                    trailing: info.state == PackState.installed
                        ? TextButton(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await (await ref.read(audioPackStoreProvider.future)).remove(info.pack);
                              ref.invalidate(packStateProvider(s.id));
                              messenger.showSnackBar(const SnackBar(content: Text(S.packRemoved)));
                            },
                            child: const Text(S.packRemove),
                          )
                        : FilledButton(
                            onPressed: () => downloadPackWithProgress(context, ref, info.pack),
                            child: Text(info.state == PackState.outdated ? S.packUpdate : S.packDownload),
                          ),
                  ),
                ),
          ]),
        ),
      ),
    );
  }
}
