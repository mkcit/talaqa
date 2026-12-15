import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/backup.dart';
import '../../core/platform/web_env.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';

final _lastBackupProvider = FutureProvider<DateTime?>((ref) => Backup.lastExport(ref.watch(databaseProvider)));

String _date(DateTime d) =>
    '${d.year}/${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// حفظ التقدّم في ملف، واستعادته على هذا الجهاز أو الجهاز الآخر.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final db = ref.read(databaseProvider);
      final json = await Backup.export(db);
      final now = DateTime.now();
      final name = 'talaqa-backup-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
      final saved = await platformEnv.saveFile(Uint8List.fromList(utf8.encode(jsonEncode(json))),
          fileName: name, mimeType: 'application/json');
      if (saved) {
        await Backup.markExported(db);
        ref.invalidate(_lastBackupProvider);
        if (mounted) _say(S.backupSaved);
      }
    } catch (_) {
      if (mounted) _say(S.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final db = ref.read(databaseProvider);
    final bytes = await platformEnv.pickFile(extensions: const ['json']);
    if (bytes == null || !mounted) return;
    final Map<String, dynamic> json;
    final BackupSummary summary;
    try {
      json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      summary = Backup.summarize(json, db);
    } on BackupException catch (e) {
      return _say(e.messageAr);
    } catch (_) {
      return _say(S.backupNotValid);
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.restoreConfirmTitle),
        content: Text(S.restoreConfirmBody(_date(summary.exportedAt), summary.sessionsDone, summary.cards)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(S.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text(S.restoreConfirm)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await Backup.restore(db, json);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _say(S.restoreFailed);
      }
      return;
    }
    // البيانات تغيّرت تحت التطبيق كله: يُعاد تشغيله ليقرأها من جديد.
    if (!platformEnv.restart() && mounted) {
      setState(() => _busy = false);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(content: Text(S.restoreReopen)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = ref.watch(_lastBackupProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.backupTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const Text(S.backupIntro),
            const SizedBox(height: 8),
            Text(last == null ? S.backupNever : S.backupLast(_date(last)), style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _busy ? null : _export,
              icon: const Icon(Icons.save_alt_rounded),
              label: const Text(S.backupSave),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.restore_rounded),
              label: const Text(S.restoreFromFile),
            ),
            const SizedBox(height: 20),
            Text(S.backupHowTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            for (final (i, step) in S.backupHowSteps.indexed) Text('${i + 1}. $step'),
            if (_busy) const Padding(padding: EdgeInsets.only(top: 16), child: LinearProgressIndicator()),
          ]),
        ),
      ),
    );
  }
}
