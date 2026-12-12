import 'package:curriculum/curriculum.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:session_engine/session_engine.dart';

import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import 'package:assessment_engine/assessment_engine.dart' show AlignmentResult, alignWords;
import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../audio/speed_control.dart';
import '../audio/take_button.dart';

part 'audio_steps.dart';

/// ما يكتبه المتعلم داخل الجلسة، ويُحفظ عند الانتقال للخطوة التالية.
class SessionDrafts {
  final sentences = <String, TextEditingController>{};
  final worked = TextEditingController();
  final missing = TextEditingController();
  int? mood;

  TextEditingController sentenceFor(String chunkId) =>
      sentences.putIfAbsent(chunkId, TextEditingController.new);

  void dispose() {
    for (final c in sentences.values) {
      c.dispose();
    }
    worked.dispose();
    missing.dispose();
  }
}

/// محتوى خطوة واحدة حسب نوعها.
class StepView extends StatelessWidget {
  const StepView({
    super.key,
    required this.step,
    required this.unit,
    required this.drafts,
    required this.onCopyPartner,
    required this.onMood,
    required this.buildWarmup,
    required this.onAddChunk,
    this.audio,
    this.contextPrefix = '',
    this.onConversationPasted,
    this.onFinalTaskTake,
  });

  final LessonStep step;
  final Unit unit;
  final SessionDrafts drafts;
  final Future<void> Function(Scenario) onCopyPartner;
  final ValueChanged<int> onMood;

  /// مراجعة البطاقات المستحقة في خطوة "إحماء الذاكرة".
  final Widget Function() buildWarmup;

  /// يضيف عبارة ضغطها المتعلم إلى بطاقاته، ويعيد رسالة تُعرض له.
  final Future<String> Function(Chunk) onAddChunk;

  /// فارغ إن لم تتوفر خدمات الصوت؛ تظهر الخطوات حينها نصاً فقط.
  final AudioDeps? audio;

  /// يميّز تسجيلات هذا الدرس عن غيره: الوحدة/الدرس.
  final String contextPrefix;

  /// يحفظ نص محادثة Claude الملصوق ويرسله إلى طابور التقييم؛ فارغ إن لم يتوفر الطابور.
  final Future<void> Function(Scenario scenario, String transcript)? onConversationPasted;

  /// يرسل تسجيل المهمة الختامية إلى طابور التقييم.
  final Future<void> Function(String recordingId, Take take)? onFinalTaskTake;

  InputText? get _text => unit.inputTexts.where((t) => t.id == step.ref).firstOrNull;

  @override
  Widget build(BuildContext context) => switch (step.type) {
        StepType.srsWarmup => buildWarmup(),
        StepType.comprehensibleInput => _InputStep(text: _text!, unit: unit, onAddChunk: onAddChunk, audio: audio),
        StepType.noticing => _NoticingStep(
            chunks: [for (final id in step.refs) ?unit.chunk(id)],
            drafts: drafts,
          ),
        StepType.shadowing when audio != null => _ShadowingPractice(text: _text!, audio: audio!),
        StepType.shadowing => _ShadowingStep(text: _text!),
        StepType.guidedProduction when audio != null =>
          _PromptsPractice(prompts: step.prompts, audio: audio!, contextId: '$contextPrefix/guided'),
        StepType.guidedProduction => _PromptsStep(hint: S.guidedHint, prompts: step.prompts),
        StepType.freeConversation => _ConversationStep(
            onPasted: onConversationPasted,
            scenario: unit.scenarios.firstWhere((s) => s.id == step.ref),
            unit: unit,
            onCopy: onCopyPartner,
          ),
        StepType.fluency432 when audio != null =>
          _FluencyPractice(prompt: step.prompt ?? '', audio: audio!, contextId: '$contextPrefix/432'),
        StepType.fluency432 => _FluencyStep(prompt: step.prompt ?? ''),
        StepType.finalTask =>
          _FinalTaskStep(task: unit.finalTask, audio: audio, contextId: '$contextPrefix/final', onTake: onFinalTaskTake),
        StepType.reflection => _ReflectionStep(drafts: drafts, onMood: onMood),
      };
}

// ─── أجزاء مشتركة ─────────────────────────────────────────────────────────

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant))),
      ]),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: children),
        ),
      );
}

TextStyle _en(BuildContext context, {double size = 16, FontWeight? weight}) =>
    TextStyle(fontSize: size, height: 1.6, fontWeight: weight, color: Theme.of(context).colorScheme.onSurface);

// ─── المدخل المفهوم ───────────────────────────────────────────────────────

class _InputStep extends StatefulWidget {
  const _InputStep({required this.text, required this.unit, required this.onAddChunk, this.audio});
  final InputText text;
  final Unit unit;
  final Future<String> Function(Chunk) onAddChunk;
  final AudioDeps? audio;

  @override
  State<_InputStep> createState() => _InputStepState();
}

class _InputStepState extends State<_InputStep> {
  bool _showText = true;

  List<Chunk> get _targets => [
        for (final id in widget.text.targetChunkIds) ?widget.unit.chunk(id),
      ];

  void _showMeaning(Chunk c) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
            EnText(c.textEn, style: _en(context, size: 20, weight: FontWeight.w600)),
            Text(c.meaningAr, style: Theme.of(context).textTheme.titleMedium),
            for (final e in c.examples) EnText(e, style: _en(context, size: 15)),
            const SizedBox(height: 4),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              icon: const Icon(Icons.add_card_outlined),
              label: const Text(S.addToCards),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(this.context);
                final message = await widget.onAddChunk(c);
                navigator.pop();
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(message)));
              },
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Panel(children: [
        Text(widget.text.titleAr, style: Theme.of(context).textTheme.titleLarge),
        const Text(S.listenTwice),
        if (widget.audio case final a?)
          _ListenButtons(audio: a, text: transcriptSegments(widget.text.transcript).join(' '), label: S.listenAll)
        else
          const _Note(icon: Icons.headphones_outlined, text: S.audioUnavailable),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _showText = !_showText),
            icon: Icon(_showText ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            label: Text(_showText ? S.hideTranscript : S.showTranscript),
          ),
        ),
      ]),
      if (_showText)
        _Panel(children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text.rich(_highlighted(context, widget.text.transcript, _targets, scheme)),
          ),
        ]),
      Text(S.chunksInText, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in _targets)
            ActionChip(label: Text(c.textEn), onPressed: () => _showMeaning(c)),
        ]),
      ),
    ]);
  }

  TextSpan _highlighted(BuildContext context, String text, List<Chunk> chunks, ColorScheme scheme) {
    final ranges = highlightRanges(text, chunks.map((c) => c.textEn));
    final mark = TextStyle(backgroundColor: scheme.tertiaryContainer, color: scheme.onTertiaryContainer);
    final spans = <TextSpan>[];
    var at = 0;
    for (final r in ranges) {
      if (r.start > at) spans.add(TextSpan(text: text.substring(at, r.start)));
      spans.add(TextSpan(text: text.substring(r.start, r.end), style: mark));
      at = r.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(style: _en(context), children: spans);
  }
}

// ─── الملاحظة والجملة الشخصية ─────────────────────────────────────────────

class _NoticingStep extends StatelessWidget {
  const _NoticingStep({required this.chunks, required this.drafts});
  final List<Chunk> chunks;
  final SessionDrafts drafts;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Padding(padding: EdgeInsets.only(bottom: 12), child: Text(S.noticingHint)),
        for (final c in chunks)
          _Panel(children: [
            EnText(c.textEn, style: _en(context, size: 19, weight: FontWeight.w600)),
            Text(c.meaningAr),
            if (c.examples.isNotEmpty) EnText(c.examples.first, style: _en(context, size: 14)),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: drafts.sentenceFor(c.id),
                decoration: const InputDecoration(labelText: S.personalSentence, border: OutlineInputBorder()),
                textInputAction: TextInputAction.next,
              ),
            ),
          ]),
      ]);
}

// ─── المحاكاة والأسئلة و4/3/2 ────────────────────────────────────────────

class _ShadowingStep extends StatelessWidget {
  const _ShadowingStep({required this.text});
  final InputText text;

  @override
  Widget build(BuildContext context) {
    final segs = transcriptSegments(text.transcript);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(S.shadowingHint)),
      const Padding(padding: EdgeInsets.only(bottom: 12), child: _Note(icon: Icons.mic_none, text: S.audioUnavailable)),
      _Panel(children: [
        for (final (i, s) in segs.indexed)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 28, child: Text('${i + 1}', style: TextStyle(color: Theme.of(context).colorScheme.outline))),
              Expanded(child: Text(s, style: _en(context))),
            ]),
          ),
      ]),
    ]);
  }
}

class _PromptsStep extends StatelessWidget {
  const _PromptsStep({required this.hint, required this.prompts});
  final String hint;
  final List<String> prompts;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(hint)),
        const Padding(padding: EdgeInsets.only(bottom: 12), child: _Note(icon: Icons.mic_none, text: S.audioUnavailable)),
        for (final p in prompts) _Panel(children: [EnText(p, style: _en(context, size: 19, weight: FontWeight.w500))]),
      ]);
}

class _FluencyStep extends StatelessWidget {
  const _FluencyStep({required this.prompt});
  final String prompt;

  static const _rounds = [4, 3, 2];

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Panel(children: [
          EnText(prompt, style: _en(context, size: 18, weight: FontWeight.w500)),
          const Text(S.fluencyHint),
        ]),
        for (final (i, m) in _rounds.indexed)
          ListTile(leading: CircleAvatar(child: Text('${i + 1}')), title: Text(S.fluencyRound(i + 1, m))),
        const _Note(icon: Icons.mic_none, text: S.audioUnavailable),
      ]);
}

// ─── المحادثة والمهمة والتأمل ─────────────────────────────────────────────

class _ConversationStep extends StatefulWidget {
  const _ConversationStep({required this.scenario, required this.unit, required this.onCopy, this.onPasted});
  final Scenario scenario;
  final Unit unit;
  final Future<void> Function(Scenario) onCopy;
  final Future<void> Function(Scenario, String)? onPasted;

  @override
  State<_ConversationStep> createState() => _ConversationStepState();
}

class _ConversationStepState extends State<_ConversationStep> {
  final _text = TextEditingController();
  bool _saved = false;

  Scenario get scenario => widget.scenario;
  Unit get unit => widget.unit;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = extractTranscript(_text.text);
    if (t.isEmpty) return;
    await widget.onPasted!(scenario, t);
    if (mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Panel(children: [
          Text(scenario.settingAr, style: Theme.of(context).textTheme.titleMedium),
          Text(S.conversationGoal, style: Theme.of(context).textTheme.labelLarge),
          Text(scenario.learnerGoalAr),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final id in scenario.targetChunkIds)
                if (unit.chunk(id) case final c?) Chip(label: Text(c.textEn)),
            ]),
          ),
        ]),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => widget.onCopy(scenario),
          icon: const Icon(Icons.record_voice_over_rounded),
          label: const Text(S.copyPartner),
        ),
        const SizedBox(height: 12),
        _Panel(children: [
          Text(S.voiceHowTitle, style: Theme.of(context).textTheme.titleSmall),
          for (final (i, step) in S.voiceSteps.indexed)
            Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
              CircleAvatar(radius: 11, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
              Expanded(child: Text(step)),
            ]),
        ]),
        if (widget.onPasted != null)
          _Panel(children: [
            Text(S.pasteConversation, style: Theme.of(context).textTheme.titleSmall),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                key: const ValueKey('conversation-paste'),
                controller: _text,
                minLines: 3,
                maxLines: 8,
                enabled: !_saved,
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: S.pasteConversationHint),
              ),
            ),
            if (_saved)
              const _Note(icon: Icons.check_circle_outline, text: S.conversationQueued)
            else
              Row(spacing: 8, children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final t = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
                    if (t != null) setState(() => _text.text = extractTranscript(t));
                  },
                  icon: const Icon(Icons.content_paste_rounded),
                  label: const Text(S.evalPasteFromClipboard),
                ),
                Expanded(child: FilledButton.tonal(onPressed: _save, child: const Text(S.saveForEvaluation))),
              ]),
          ]),
      ]);
}

class _FinalTaskStep extends StatelessWidget {
  const _FinalTaskStep({required this.task, required this.audio, required this.contextId, this.onTake});
  final Task task;
  final AudioDeps? audio;
  final String contextId;
  final Future<void> Function(String recordingId, Take take)? onTake;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Panel(children: [
          Text(S.finalTaskTitle, style: Theme.of(context).textTheme.titleLarge),
          Text(task.promptAr),
          EnText(task.promptEn, style: _en(context, size: 15)),
        ]),
        _Panel(children: [
          Text(S.rubricTitle, style: Theme.of(context).textTheme.titleSmall),
          for (final c in task.rubric.criteria) Text('• ${c.nameAr}: ${c.levels[c.levels.keys.last]}'),
        ]),
        if (audio case final a?)
          _FinalTaskPractice(task: task, audio: a, contextId: contextId, onQueued: onTake)
        else
          const _Note(icon: Icons.mic_none, text: S.audioUnavailable),
      ]);
}

class _ReflectionStep extends StatefulWidget {
  const _ReflectionStep({required this.drafts, required this.onMood});
  final SessionDrafts drafts;
  final ValueChanged<int> onMood;

  @override
  State<_ReflectionStep> createState() => _ReflectionStepState();
}

class _ReflectionStepState extends State<_ReflectionStep> {
  static const _moods = [1, 2, 3, 4, 5];

  @override
  Widget build(BuildContext context) => _Panel(children: [
        Text(S.reflectWorked, style: Theme.of(context).textTheme.titleMedium),
        TextField(controller: widget.drafts.worked, maxLines: 2, decoration: const InputDecoration(border: OutlineInputBorder())),
        Text(S.reflectMissing, style: Theme.of(context).textTheme.titleMedium),
        TextField(
          controller: widget.drafts.missing,
          decoration: const InputDecoration(hintText: S.reflectMissingHint, border: OutlineInputBorder()),
        ),
        Text(S.reflectMood, style: Theme.of(context).textTheme.titleMedium),
        Wrap(spacing: 8, children: [
          for (final m in _moods)
            ChoiceChip(
              label: Text('$m'),
              selected: widget.drafts.mood == m,
              onSelected: (_) {
                setState(() => widget.drafts.mood = m);
                widget.onMood(m);
              },
            ),
        ]),
      ]);
}

/// ينسخ نصاً إلى الحافظة، ويعيد false إن رفضها النظام أو المتصفح.
Future<bool> copyToClipboard(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } catch (_) {
    return false;
  }
}

/// نص المحادثة من رد Claude: ما داخل كتلة الكود إن وُجدت، وإلا النص كما هو.
String extractTranscript(String pasted) {
  final fence = RegExp(r'```[a-zA-Z]*\s*([\s\S]*?)```').firstMatch(pasted);
  return (fence?.group(1) ?? pasted).trim();
}
