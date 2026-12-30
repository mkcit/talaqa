import 'package:assessment_engine/assessment_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:session_engine/session_engine.dart' show fullTextOf;

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import '../guide/guide.dart';
import '../audio/take_button.dart';
import '../evaluation/evaluation_providers.dart';
import '../evaluation/evaluation_store.dart';

/// معالج تحديد المستوى (FR-01 إلى FR-05): الهدف، المفردات، الكلام، النتيجة.
class PlacementScreen extends StatefulWidget {
  const PlacementScreen({
    super.key,
    required this.config,
    required this.onComplete,
    this.audio,
    this.evaluation,
    this.onStartAt,
  });

  final PlacementConfig config;

  /// يحفظ النتيجة (حدث placement_completed).
  final Future<void> Function(Map<String, Object?> result) onComplete;

  /// ينقل المتعلم إلى المرحلة المقترحة (أو أقرب متاح لها)، ويعيد رمز ما اختير.
  final Future<String?> Function(String suggestedCode)? onStartAt;
  final AudioDeps? audio;
  final EvaluationDeps? evaluation;

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  int _step = 0;
  final _goal = TextEditingController();
  int _daily = 40;
  int _item = 0;
  final _known = <String>{};
  int _task = 0;
  final _recorded = <String>{};
  VocabularyResult? _vocab;

  // الخطوات: 0 الهدف، 1 المفردات، 2 الاستماع، 3 الكلام، 4 النتيجة.
  static const _listenStep = 2, _speakStep = 3, _resultStep_ = 4;

  /// الاستماع ممكن إن وُجدت نصوصه وصوت يشغّلها.
  bool get _hasListening => c.listening.isNotEmpty && widget.audio != null;
  int _li = 0;
  final _liPicked = <int, int>{};
  final _liScores = <int>[];
  String? _listening;

  PlacementConfig get c => widget.config;

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  void _answer(bool known) {
    if (known) _known.add(c.items[_item]);
    setState(() {
      _item++;
      if (_item == c.items.length) {
        _vocab = scoreVocabulary(_known, c);
        _step = _hasListening ? _listenStep : _speakStep;
      }
    });
  }

  /// الرجوع سؤالاً واحداً؛ إجابة السؤال الذي نرجع إليه تُلغى ليُجاب من جديد.
  void _back() => setState(() {
    switch (_step) {
      case 1 when _item > 0:
        _item--;
        _known.remove(c.items[_item]);
      case 1:
        _step = 0;
      case _listenStep when _li > 0:
        _li--;
        _liScores.removeLast();
        _liPicked.clear();
      case _listenStep:
        _toLastVocab();
      case _speakStep when _task > 0:
        _task--;
      case _speakStep when _hasListening:
        _step = _listenStep;
        _li = _liScores.length - 1;
        _liScores.removeLast();
        _liPicked.clear();
        _listening = null;
      case _speakStep:
        _toLastVocab();
    }
  });

  void _toLastVocab() {
    _step = 1;
    _vocab = null;
    _item = c.items.length - 1;
    _known.remove(c.items[_item]);
  }

  /// ينهي نص الاستماع الحالي: إن لم يُفهم أو كان الأخير، يُحسب المستوى ويُنتقل إلى الكلام.
  void _nextListening() {
    final item = c.listening[_li];
    final right = [
      for (final (i, q) in item.questions.indexed)
        if (_liPicked[i] == q.answer) 1,
    ].length;
    widget.audio?.speaker.stop();
    setState(() {
      _liScores.add(right);
      _liPicked.clear();
      if (right < c.listeningPassMin || _li == c.listening.length - 1) {
        _listening = scoreListening(_liScores, c);
        _step = _speakStep;
      } else {
        _li++;
      }
    });
  }

  /// زر الرجوع والسحب للخلف: سؤال سابق أثناء الاختبار، ومغادرة في البداية والنهاية.
  bool get _inTest => _step >= 1 && _step <= _speakStep;

  Widget _previousButton() =>
      TextButton.icon(onPressed: _back, icon: const Icon(Icons.arrow_back_rounded), label: const Text(S.previous));

  Future<void> _onTake(PlacementTask task, Take take) async {
    final audio = widget.audio!;
    final id = await audio.store.save(
      contextType: 'placement',
      contextId: 'placement/${task.id}',
      take: take,
      extra: {'promptEn': task.promptEn},
    );
    if (take.heardSomething && widget.evaluation != null) {
      await widget.evaluation!.store.enqueue(
        EvalRequest(
          recordingId: id,
          unitId: 'placement',
          contextType: 'placement',
          stageCode: _vocab!.stage,
          taskPrompt: task.promptEn,
          targetChunks: const [],
          rubric: 'اختبار تحديد مستوى: قدّر الأبعاد بدقة على المقياس كله، دون افتراض مستوى مسبق.',
          transcript: take.transcript!,
          durationSec: take.durationSec,
        ),
      );
    }
    if (mounted) setState(() => _recorded.add(task.id));
  }

  String get _finalStage => combinedStage(_vocab!.stage, _listening, c);

  Future<void> _finish() async {
    final v = _vocab!;
    await widget.onComplete({
      'goal': _goal.text.trim(),
      'dailyMinutes': _daily,
      'vocabEstimate': v.estimate.round(),
      'falseAlarmRate': v.falseAlarmRate,
      'reliable': v.reliable,
      'stage': _finalStage,
      'vocabStage': v.stage,
      'listeningStage': ?_listening,
      'listeningScores': _liScores,
      'knownItems': _known.toList(),
      'speakingTasks': _recorded.toList(),
    });
    if (mounted) setState(() => _step = _resultStep_);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_inTest,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: Scaffold(
      appBar: AppBar(title: const Text(S.placementTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              LinearProgressIndicator(value: (_step + 1) / 5),
              const SizedBox(height: 20),
              switch (_step) {
                0 => _goalStep(context),
                1 => _vocabStep(context),
                _listenStep => _listeningStep(context),
                _speakStep => _speakingStep(context),
                _ => _resultStep(context),
              },
            ],
          ),
        ),
      ),
    ),
  );

  Widget _goalStep(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      const Text(S.placementIntro),
      Text(S.placementGoal, style: Theme.of(context).textTheme.titleMedium),
      TextField(
        controller: _goal,
        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: S.placementGoalHint),
      ),
      Text(S.placementDaily, style: Theme.of(context).textTheme.titleMedium),
      Wrap(
        spacing: 8,
        children: [
          for (final m in const [10, 20, 40])
            ChoiceChip(label: Text(S.minutes(m)), selected: _daily == m, onSelected: (_) => setState(() => _daily = m)),
        ],
      ),
      const SizedBox(height: 8),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: () => setState(() => _step = 1),
        child: const Text(S.placementStart),
      ),
    ],
  );

  Widget _vocabStep(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(S.vocabTitle, style: theme.textTheme.titleMedium),
        const GuideCard(id: 'placement', guide: placementVocabGuide),
        Text(S.itemOf(_item + 1, c.items.length), textAlign: TextAlign.center),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: EnText(c.items[_item], style: theme.textTheme.displaySmall, center: true),
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: () => _answer(false),
                child: const Text(S.iDontKnow),
              ),
            ),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: () => _answer(true),
                child: const Text(S.iKnow),
              ),
            ),
          ],
        ),
        Align(alignment: AlignmentDirectional.centerStart, child: _previousButton()),
      ],
    );
  }

  Widget _listeningStep(BuildContext context) {
    final theme = Theme.of(context);
    final item = c.listening[_li];
    final audio = widget.audio!;
    bool ar(String t) => RegExp(r'[\u0600-\u06FF]').hasMatch(t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(S.listeningTitle, style: theme.textTheme.titleMedium),
        const GuideCard(id: 'placement', guide: placementListeningGuide),
        Text(S.itemOf(_li + 1, c.listening.length), textAlign: TextAlign.center),
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => audio.speaker.speak(fullTextOf(item.transcript)),
          icon: const Icon(Icons.volume_up_rounded),
          label: const Text(S.listenAll),
        ),
        for (final (qi, q) in item.questions.indexed)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  ar(q.q) ? Text('${qi + 1}. ${q.q}', style: theme.textTheme.titleSmall) : EnText('${qi + 1}. ${q.q}'),
                  for (final (oi, o) in q.options.indexed)
                    // الاختبار يقيس: لا تُكشف الإجابة الصحيحة.
                    Directionality(
                      textDirection: ar(o) ? TextDirection.rtl : TextDirection.ltr,
                      child: ChoiceChip(
                        label: SizedBox(width: double.infinity, child: Text(o)),
                        selected: _liPicked[qi] == oi,
                        onSelected: (_) => setState(() => _liPicked[qi] = oi),
                      ),
                    ),
                ],
              ),
            ),
          ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _liPicked.length == item.questions.length ? _nextListening : null,
          child: const Text(S.next),
        ),
        Align(alignment: AlignmentDirectional.centerStart, child: _previousButton()),
      ],
    );
  }

  Widget _speakingStep(BuildContext context) {
    final task = c.speakingTasks[_task];
    final last = _task == c.speakingTasks.length - 1;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(S.speakingTitle, style: theme.textTheme.titleMedium),
        const GuideCard(id: 'placement', guide: placementSpeakingGuide),
        Text(S.taskOf(_task + 1, c.speakingTasks.length), style: theme.textTheme.labelLarge),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(task.promptAr, style: theme.textTheme.titleMedium),
                EnText(task.promptEn, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        if (widget.audio case final a?)
          TakeButton(
            key: ValueKey('placement-${task.id}'),
            audio: a,
            maxSec: task.maxSec,
            label: _recorded.contains(task.id) ? S.repeat : S.record,
            onTake: (t) => _onTake(task, t),
          )
        else
          const Text(S.audioUnavailable),
        if (_recorded.contains(task.id)) Text(S.recorded, style: TextStyle(color: theme.colorScheme.primary)),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey('placement-next'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => last ? _finish() : setState(() => _task++),
          child: Text(_recorded.contains(task.id) ? S.next : S.skip),
        ),
        Align(alignment: AlignmentDirectional.centerStart, child: _previousButton()),
      ],
    );
  }

  Widget _resultStep(BuildContext context) {
    final v = _vocab!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(S.placementResult, style: theme.textTheme.titleLarge),
        Text(S.vocabEstimate((v.estimate / 50).round() * 50)),
        Text(S.vocabLevel(v.stage)),
        if (_listening case final l?) Text(S.listeningLevel(l)),
        Text(S.startStage(_finalStage), style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
        if (_listening != null && _finalStage != v.stage) Text(S.listeningLowered, style: theme.textTheme.bodySmall),
        if (!v.reliable) Text(S.unreliable, style: TextStyle(color: theme.colorScheme.error)),
        const Text(S.placementNextSteps),
        const SizedBox(height: 8),
        if (widget.onStartAt != null)
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () async {
              final navigator = Navigator.of(context);
              await widget.onStartAt!(_finalStage);
              navigator.pop();
            },
            child: Text(S.startAtStage(_finalStage)),
          ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(S.done),
        ),
      ],
    );
  }
}
