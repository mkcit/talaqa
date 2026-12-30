import 'dart:async';

import 'package:curriculum/curriculum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:session_engine/session_engine.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../evaluation/evaluation_providers.dart';
import '../evaluation/evaluation_store.dart';
import '../evaluation/pending_screen.dart' show openClaudeApp;
import '../../core/ui/strings.dart';
import '../guide/guide.dart';
import '../memory/memory_providers.dart';
import '../memory/review_view.dart';
import 'session_store.dart';
import 'step_views.dart';

/// مشغّل الجلسة اليومية: خطوة واحدة في كل وقت، بمؤقت ووقت مقترح.
///
/// الموضع يُحفظ كل [SessionConfig.checkpointSeconds] ثانية، وعند خروج التطبيق
/// إلى الخلفية، وعند كل انتقال. فإن انقطعت الكهرباء تُستأنف الجلسة من الخطوة نفسها.
class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.store,
    required this.unit,
    required this.lesson,
    required this.plan,
    required this.session,
    required this.stageCode,
    required this.config,
    required this.partnerTemplate,
    required this.memory,
    this.audio,
    this.evaluation,
    this.openClaude = openClaudeApp,
    this.guides,
    this.previousLesson,
  });

  final SessionStore store;
  final Unit unit;
  final Lesson lesson;
  final SessionPlan plan;
  final ActiveSession session;
  final String stageCode;
  final SessionConfig config;
  final String partnerTemplate;
  final MemoryDeps memory;
  final AudioDeps? audio;

  /// طابور التقييم؛ فارغ إن لم يتوفر (المحادثة والمهمة تُحفظان دون تقييم).
  final EvaluationDeps? evaluation;

  /// يفتح Claude بعد نسخ التعليمات. يُستبدل في الاختبارات.
  final Future<void> Function() openClaude;

  /// الشروح التي أخفاها المتعلم؛ فارغ: كلها ظاهرة.
  final GuidePrefs? guides;

  /// يفتح الدرس المنجز السابق ثم يعود إلى هذه الجلسة؛ فارغ إن لم يوجد درس قبله.
  final Future<void> Function(BuildContext)? previousLesson;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> with WidgetsBindingObserver {
  late SessionCursor _cursor = widget.session.cursor;
  final _drafts = SessionDrafts();
  Timer? _timer;
  int _sinceCheckpoint = 0;
  bool _busy = false;

  /// المتعلم في درس سابق فوق هذه الجلسة: وقته هناك لا يُحسب هنا.
  bool _away = false;

  bool get _isReview => widget.plan.mode == SessionMode.review;

  String get _id => widget.session.sessionId;
  LessonStep get _step => widget.plan.steps[_cursor.stepIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // مقاطع الوحدة تُجلب في الخلفية من البداية، فلا يتأخر الصوت عند كل جملة.
    if (widget.audio case final a?) unawaited(a.prefetchUnit(widget.unit.id));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_cursor.isComplete || _away) return;
    setState(() => _cursor = _cursor.tick(1));
    if (++_sinceCheckpoint >= widget.config.checkpointSeconds) _checkpoint();
  }

  void _checkpoint() {
    _sinceCheckpoint = 0;
    if (!_cursor.isComplete) unawaited(widget.store.checkpoint(_id, _cursor));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _checkpoint();
  }

  @override
  void dispose() {
    _checkpoint();
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _drafts.dispose();
    super.dispose();
  }

  /// يحفظ ما كتبه المتعلم في الخطوة الحالية قبل مغادرتها.
  Future<void> _saveStepOutput() async {
    switch (_step.type) {
      case StepType.noticing:
        // كل عبارة لوحظت تصبح بطاقتين: إنتاج من المعنى العربي، وإكمال من جملتك.
        final now = DateTime.now().toUtc();
        final cards = <StudyCard>[];
        for (final id in _step.refs) {
          final text = _drafts.sentenceFor(id).text.trim();
          if (text.isNotEmpty) await widget.store.recordPersonalSentence(_id, id, text);
          final chunk = widget.unit.chunk(id);
          if (chunk != null) {
            cards.addAll(
              cardsForNoticedChunk(
                chunk,
                unitId: widget.unit.id,
                personalSentence: text.isEmpty ? null : text,
                now: now,
              ),
            );
          }
        }
        await widget.memory.store.addCards(cards);
      case StepType.reflection:
        final worked = _drafts.worked.text.trim();
        final missing = _drafts.missing.text.trim();
        if (worked.isNotEmpty || missing.isNotEmpty || _drafts.mood != null) {
          await widget.store.recordReflection(_id, whatWorked: worked, missingPhrase: missing, mood: _drafts.mood);
        }
      default:
        break;
    }
  }

  /// الخطوات التي حُفظ ناتجها، حتى لا تتكرر البطاقات إذا رجع المتعلم ثم تقدّم مرة أخرى.
  final _savedSteps = <int>{};

  Future<void> _next() async {
    if (_busy) return;
    _movedBack = false;
    setState(() => _busy = true);
    try {
      if (_savedSteps.add(_cursor.stepIndex)) await _saveStepOutput();
      final next = await widget.store.advance(_id, widget.plan, _cursor);
      _sinceCheckpoint = 0;
      if (mounted) setState(() => _cursor = next);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// آخر حركة كانت رجوعاً: الخطوة الفارغة لا تُتخطى عندها، وإلا علق المتعلم بين خطوتين.
  bool _movedBack = false;

  /// خطوة لا شيء فيها (مراجعة بلا بطاقات مستحقة) تُتخطى تلقائياً عند التقدّم.
  void _skipEmptyStep() {
    if (_movedBack || _busy || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.emptyStepSkipped)));
      _next();
    });
  }

  /// الخطوة السابقة؛ ما كتبه المتعلم يبقى في المسودات.
  Future<void> _previous() async {
    if (_busy || _cursor.isFirstStep) return;
    _movedBack = true;
    await widget.audio?.speaker.stop();
    final prev = _cursor.previous();
    await widget.store.checkpoint(_id, prev);
    _sinceCheckpoint = 0;
    if (mounted) setState(() => _cursor = prev);
  }

  Future<void> _openPreviousLesson() async {
    if (_busy) return;
    _checkpoint();
    await widget.audio?.speaker.stop();
    if (!mounted) return;
    _away = true;
    try {
      await widget.previousLesson!(context);
    } finally {
      _away = false;
    }
  }

  String _rubricText(Rubric r) =>
      [for (final c in r.criteria) '${c.nameAr}: ${c.levels.entries.map((e) => '${e.key}=${e.value}').join('، ')}']
          .join('\n');

  Future<void> _queueConversation(Scenario scenario, String transcript) async {
    final e = widget.evaluation!;
    final id = await e.recordings.save(
      contextType: 'conversation',
      contextId: '${widget.unit.id}/${scenario.id}',
      take: Take(durationSec: 0, transcript: transcript, engine: 'paste'),
    );
    await e.store.enqueue(
      EvalRequest(
        recordingId: id,
        unitId: widget.unit.id,
        contextType: 'conversation',
        stageCode: widget.stageCode,
        taskPrompt: '${scenario.settingAr}\n${scenario.learnerGoalAr}',
        targetChunks: [
          for (final c in scenario.targetChunkIds) ?widget.unit.chunk(c)?.textEn,
          for (final r in scenario.recycled) r.textEn,
        ],
        rubric: 'محادثة حرة: قدّر التفاعل والدقة والطلاقة والثروة والتماسك من أدوار المتعلم وحده (لا أدوار الشريك).',
        transcript: transcript,
      ),
    );
  }

  Future<void> _queueFinalTask(String recordingId, Take take) async {
    final task = widget.unit.finalTask;
    await widget.evaluation!.store.enqueue(
      EvalRequest(
        recordingId: recordingId,
        unitId: widget.unit.id,
        contextType: 'task',
        stageCode: widget.stageCode,
        taskPrompt: task.promptEn,
        targetChunks: [for (final c in widget.unit.chunks.take(12)) c.textEn],
        rubric: _rubricText(task.rubric),
        transcript: take.transcript!,
        durationSec: take.durationSec,
      ),
    );
  }

  Future<String> _addChunk(Chunk chunk) async {
    final added = await widget.memory.store.addCards([
      cardForTappedChunk(chunk, unitId: widget.unit.id, now: DateTime.now().toUtc()),
    ]);
    return added > 0 ? S.addedToCards : S.alreadyInCards;
  }

  Future<void> _copyPartner(Scenario scenario) async {
    final text = partnerPrompt(
      template: widget.partnerTemplate,
      scenario: scenario,
      unit: widget.unit,
      stageCode: widget.stageCode,
      config: widget.config,
    );
    final ok = await copyToClipboard(text);
    if (ok) await widget.store.recordPartnerPromptCopied(_id, scenario.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? S.copied : S.failed)));
    if (ok) await widget.openClaude();
  }

  @override
  Widget build(BuildContext context) {
    if (_cursor.isComplete) return _DoneView(plan: widget.plan, lesson: widget.lesson, cursor: _cursor);
    final theme = Theme.of(context);
    final steps = widget.plan.steps;
    final nextLabel = _cursor.isLastStep(widget.plan)
        ? (_isReview ? S.finishReview : S.finishSession)
        : '${S.next}: ${steps[_cursor.stepIndex + 1].type.labelAr}';

    return PopScope(
      canPop: _cursor.isFirstStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _previous();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: S.closeSession,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${switch (widget.plan.mode) {
                  SessionMode.full => widget.lesson.titleAr,
                  SessionMode.minimum => SessionMode.minimum.labelAr,
                  SessionMode.review => '${SessionMode.review.labelAr}: ${widget.lesson.titleAr}',
                }} · ${_step.type.labelAr}',
                style: theme.textTheme.titleMedium,
              ),
              Text(S.stepOf(_cursor.stepIndex + 1, steps.length), style: theme.textTheme.bodySmall),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              // الوقت المنقضي بهدوء بدل عدّ تنازلي يضغط على المتعلم.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
                  Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.outline),
                  Text(
                    formatClock(_cursor.totalElapsedSec + _cursor.stepElapsedSec),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ]),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(
                spacing: 4,
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: i < _cursor.stepIndex
                              ? theme.colorScheme.primary
                              : i == _cursor.stepIndex
                              ? theme.colorScheme.primary.withValues(alpha: 0.45)
                              : theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        GuideCard(
                          key: ValueKey('guide-${_cursor.stepIndex}'),
                          id: _step.type.key,
                          guide: guideFor(_step, widget.unit),
                          prefs: widget.guides,
                        ),
                        StepView(
                          key: ValueKey(_cursor.stepIndex),
                          step: _step,
                          unit: widget.unit,
                          drafts: _drafts,
                          onCopyPartner: _copyPartner,
                          onMood: (_) {},
                          buildWarmup: () => ReviewSessionView(
                            deps: widget.memory,
                            audio: widget.audio,
                            stageCode: widget.stageCode,
                            limit: _step.minutes * Duration.secondsPerMinute ~/ widget.config.reviewSecondsPerCard,
                            onEmpty: _skipEmptyStep,
                          ),
                          onAddChunk: _addChunk,
                          onComprehension: (textId, i, correct) =>
                              widget.store.recordComprehension(_id, textId, i, correct),
                          audio: widget.audio,
                          contextPrefix: '${widget.unit.id}/${widget.lesson.id}',
                          onConversationPasted: widget.evaluation == null ? null : _queueConversation,
                          onFinalTaskTake: widget.evaluation == null ? null : _queueFinalTask,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Row(
                    children: [
                      if (!_cursor.isFirstStep) ...[
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                          onPressed: _busy ? null : _previous,
                          // arrow_back تنقلب تلقائياً في الواجهة العربية فتشير إلى اليمين.
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text(S.previous, style: TextStyle(fontSize: 17)),
                        ),
                        const SizedBox(width: 12),
                      ] else if (widget.previousLesson != null) ...[
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                          onPressed: _busy ? null : _openPreviousLesson,
                          icon: const Icon(Icons.history_edu_rounded),
                          label: const Text(S.previousLesson, style: TextStyle(fontSize: 17)),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                          onPressed: _busy ? null : _next,
                          child: Text(nextLabel, style: const TextStyle(fontSize: 17)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.plan, required this.lesson, required this.cursor});
  final SessionPlan plan;
  final Lesson lesson;
  final SessionCursor cursor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = (cursor.totalElapsedSec / Duration.secondsPerMinute).round();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Icon(Icons.check_circle_rounded, size: 72, color: theme.colorScheme.primary),
                Text(S.sessionDone, style: theme.textTheme.headlineMedium),
                Text(
                  switch (plan.mode) {
                    SessionMode.minimum => S.sessionDoneMinimum,
                    SessionMode.review => S.reviewDone(lesson.titleAr),
                    SessionMode.full => S.sessionDoneLesson(lesson.titleAr),
                  },
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                Text(S.sessionDuration(minutes)),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(240, 52)),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(plan.mode == SessionMode.review ? S.backToLesson : S.backHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
