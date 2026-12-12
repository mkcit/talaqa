import 'package:assessment_engine/assessment_engine.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import '../session/step_views.dart' show copyToClipboard;
import 'evaluation_providers.dart';
import 'evaluation_store.dart';
import 'report_view.dart';

/// يفتح محادثة جديدة في تطبيق Claude (أو موقعه إن لم يكن مثبتاً).
Future<void> openClaudeApp() async {
  try {
    await launchUrl(Uri.parse('https://claude.ai/new'), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// «التقييمات المعلّقة» (FR-44، FR-45): نسخ الطلب المجمّع إلى Claude، ثم لصق
/// رده والتحقق منه وحفظه، وعرض التقارير.
class PendingEvaluationsScreen extends ConsumerStatefulWidget {
  const PendingEvaluationsScreen({super.key, this.openClaude = openClaudeApp, this.readClipboardOnResume = !kIsWeb});

  /// يفتح تطبيق Claude أو موقعه. يُستبدل في الاختبارات.
  final Future<void> Function() openClaude;

  /// على الويب يطلب المتصفح إذناً لكل قراءة من الحافظة، فلا نقرؤها وحدنا.
  final bool readClipboardOnResume;

  @override
  ConsumerState<PendingEvaluationsScreen> createState() => _PendingEvaluationsScreenState();
}

class _PendingEvaluationsScreenState extends ConsumerState<PendingEvaluationsScreen> with WidgetsBindingObserver {
  final _paste = TextEditingController();
  List<QueuedEvaluation>? _open;
  List<DoneEvaluation> _done = const [];
  List<String> _problems = const [];
  Set<String> _justApplied = const {};
  bool _busy = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _paste.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final store = await ref.read(evaluationStoreProvider.future);
    final open = await store.open();
    final done = await store.done();
    if (!mounted) return;
    setState(() {
      _open = open;
      _done = done.reversed.toList();
    });
    ref.invalidate(openEvaluationsCountProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.readClipboardOnResume) _checkClipboard();
  }

  /// عند العودة من Claude: إن كانت في الحافظة نتيجة لعناصر ننتظرها، نسأل.
  Future<void> _checkClipboard() async {
    final open = _open;
    if (_asking || open == null || !open.any((q) => q.copied)) return;
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (text == null || !mounted) return;
    final parsed = parseEvaluatorOutput(text);
    if (!parsed.ok || matchResults(parsed.results, open.map((q) => q.id)).missing.length == open.length) return;
    _asking = true;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: const Text(S.evalFoundInClipboard),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(S.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text(S.evalImport)),
        ],
      ),
    );
    _asking = false;
    if (yes == true) {
      _paste.text = text;
      await _save();
    }
  }

  Future<void> _copyAndOpen() async {
    final open = _open ?? const [];
    if (open.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final template = await ref.read(evaluatorTemplateProvider.future);
    final prompt = buildEvaluatorPrompt(template, [for (final q in open) q.request.toItem(q.id)]);
    final ok = await copyToClipboard(prompt);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? S.evalCopied : S.evalCopyFailed)));
    if (!ok) return;
    await (await ref.read(evaluationStoreProvider.future)).markCopied([for (final q in open) q.id]);
    await _reload();
    await widget.openClaude();
  }

  Future<void> _pasteFromClipboard() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (text != null) setState(() => _paste.text = text);
  }

  Future<void> _save() async {
    final parsed = parseEvaluatorOutput(_paste.text);
    if (!parsed.ok) {
      setState(() => _problems = parsed.problems);
      return;
    }
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await (await ref.read(evaluationStoreProvider.future)).apply(parsed.results);
    await _reload();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problems = outcome.unknown.isEmpty ? const [] : [S.evalUnknownIds, ...outcome.unknown];
      _justApplied = outcome.applied.toSet();
      if (outcome.applied.isNotEmpty) _paste.clear();
    });
    if (outcome.applied.isNotEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(S.evalSaved(outcome.applied.length, outcome.cardsAdded))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(S.pendingEvaluations)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: open == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Text('${S.evalWaiting} (${open.length})', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (open.isEmpty) const Text(S.evalNone),
                  for (final q in open)
                    Card(
                      child: ListTile(
                        leading: Icon(q.copied ? Icons.mark_email_read_outlined : Icons.hourglass_empty_rounded),
                        title: Text(S.contextLabel(q.request.contextType)),
                        subtitle: EnText(
                          q.request.transcript.length > 90 ? '${q.request.transcript.substring(0, 90)}…' : q.request.transcript,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                  if (open.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(S.evalStep1, style: theme.textTheme.titleSmall),
                    const Text(S.evalStep1Hint),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: _copyAndOpen,
                      icon: const Icon(Icons.copy_all_rounded),
                      label: const Text(S.evalCopyOpen),
                    ),
                    const SizedBox(height: 20),
                    Text(S.evalStep2, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: TextField(
                        key: const ValueKey('eval-paste'),
                        controller: _paste,
                        minLines: 4,
                        maxLines: 10,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: S.evalPasteHint),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(spacing: 8, children: [
                      OutlinedButton.icon(
                        onPressed: _pasteFromClipboard,
                        icon: const Icon(Icons.content_paste_rounded),
                        label: const Text(S.evalPasteFromClipboard),
                      ),
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('eval-save'),
                          onPressed: _busy ? null : _save,
                          child: const Text(S.evalSave),
                        ),
                      ),
                    ]),
                  ],
                  if (_problems.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (_problems.first != S.evalUnknownIds)
                          Text(S.evalProblems, style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
                        for (final p in _problems) Text('• $p', style: TextStyle(color: theme.colorScheme.error)),
                      ]),
                    ),
                  if (_done.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(S.evalHistory, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final d in _done) EvaluationReport(evaluation: d, initiallyExpanded: _justApplied.contains(d.id)),
                  ],
                ]),
        ),
      ),
    );
  }
}
