part of 'step_views.dart';

/// زرّا «استمع» و«ببطء» لنص إنجليزي.
class _ListenButtons extends StatelessWidget {
  const _ListenButtons({required this.audio, required this.text, this.label = S.listen});
  final AudioDeps audio;
  final String text;
  final String label;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(
          onPressed: () => audio.speaker.speak(text),
          icon: const Icon(Icons.volume_up_rounded),
          label: Text(label),
        ),
        OutlinedButton.icon(
          onPressed: () => audio.speaker.speak(text, slow: true),
          icon: const Icon(Icons.slow_motion_video_rounded),
          label: const Text(S.listenSlow),
        ),
        SpeedButton(audio: audio),
      ]);
}

/// ما يظهر تحت المحاولة حين لا نستطيع قياسها.
Widget? _takeProblem(Take take) {
  if (take.transcript == null) return const _Note(icon: Icons.info_outline, text: S.noRecognizer);
  if (!take.heardSomething) return const _Note(icon: Icons.hearing_disabled_outlined, text: S.heardNothing);
  return null;
}

// ─── المحاكاة: جملة جملة، والكلمات ملوّنة بما سُمع ─────────────────────────

class _ShadowingPractice extends StatefulWidget {
  const _ShadowingPractice({required this.text, required this.audio});
  final InputText text;
  final AudioDeps audio;

  @override
  State<_ShadowingPractice> createState() => _ShadowingPracticeState();
}

class _ShadowingPracticeState extends State<_ShadowingPractice> {
  late final _segments = transcriptSegments(widget.text.transcript);
  final _results = <int, AlignmentResult>{};
  final _takes = <int, Take>{};

  Future<void> _onTake(int i, Take take) async {
    final metrics = <String, double>{};
    AlignmentResult? result;
    if (take.heardSomething) {
      result = alignWords(_segments[i], take.transcript!);
      metrics['shadowingClarityPct'] = result.clarityPct;
    }
    await widget.audio.store.save(
      contextType: 'shadowing',
      contextId: '${widget.text.id}#$i',
      take: take,
      metrics: metrics,
      extra: {'reference': _segments[i]},
    );
    if (!mounted) return;
    setState(() {
      _takes[i] = take;
      if (result != null) _results[i] = result;
    });
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Padding(padding: EdgeInsets.only(bottom: 8), child: Text(S.shadowingHint)),
        const Padding(padding: EdgeInsets.only(bottom: 12), child: MatchLegend()),
        for (final (i, s) in _segments.indexed)
          _Panel(children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 28, child: Text('${i + 1}', style: TextStyle(color: Theme.of(context).colorScheme.outline))),
                Expanded(
                  child: switch (_results[i]) {
                    final r? => AlignedWordsText(result: r),
                    null => Text(s, style: _en(context, size: 17)),
                  },
                ),
              ]),
            ),
            if (_results[i] case final r?)
              Text(S.clarity(r.clarityPct.round()), style: Theme.of(context).textTheme.labelLarge),
            if (_takes[i] case final t?) ?_takeProblem(t),
            Row(spacing: 8, children: [
              Expanded(child: _ListenButtons(audio: widget.audio, text: s)),
              SizedBox(
                width: 150,
                child: TakeButton(
                  audio: widget.audio,
                  compact: true,
                  label: _takes.containsKey(i) ? S.repeat : S.record,
                  onTake: (t) => _onTake(i, t),
                ),
              ),
            ]),
          ]),
      ]);
}

// ─── الإنتاج الموجّه: يُقرأ السؤال ثم يُفتح الميكروفون، ويُقاس زمن الاستجابة ──

class _PromptsPractice extends StatefulWidget {
  const _PromptsPractice({required this.prompts, required this.audio, required this.contextId});
  final List<String> prompts;
  final AudioDeps audio;
  final String contextId;

  @override
  State<_PromptsPractice> createState() => _PromptsPracticeState();
}

class _PromptsPracticeState extends State<_PromptsPractice> {
  final _takes = <int, Take>{};

  Future<void> _onTake(int i, Take take) async {
    await widget.audio.store.save(
      contextType: 'guided',
      contextId: '${widget.contextId}#$i',
      take: take,
      metrics: {'responseLatencySec': ?take.firstWordSec},
      extra: {'prompt': widget.prompts[i]},
    );
    if (mounted) setState(() => _takes[i] = take);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Padding(padding: EdgeInsets.only(bottom: 12), child: Text(S.guidedHint)),
        for (final (i, p) in widget.prompts.indexed)
          _Panel(children: [
            EnText(p, style: _en(context, size: 19, weight: FontWeight.w500)),
            if (_takes[i] case final t?) ...[
              ?_takeProblem(t),
              if (t.heardSomething) ...[
                Text(S.youSaid, style: Theme.of(context).textTheme.labelLarge),
                EnText(t.transcript!, style: _en(context, size: 15)),
              ],
              if (t.firstWordSec case final s?)
                Text(S.latency(s.toStringAsFixed(1)), style: Theme.of(context).textTheme.labelLarge),
            ],
            TakeButton(
              audio: widget.audio,
              label: _takes.containsKey(i) ? S.repeat : S.askAndAnswer,
              icon: Icons.record_voice_over_rounded,
              beforeStart: () => widget.audio.speaker.speak(p),
              onTake: (t) => _onTake(i, t),
            ),
          ]),
      ]);
}

// ─── 4/3/2: ثلاث محاولات تقصر مدتها، تُفتح بالترتيب ──────────────────────

class _FluencyPractice extends StatefulWidget {
  const _FluencyPractice({required this.prompt, required this.audio, required this.contextId});
  final String prompt;
  final AudioDeps audio;
  final String contextId;

  static const rounds = [4, 3, 2];

  @override
  State<_FluencyPractice> createState() => _FluencyPracticeState();
}

class _FluencyPracticeState extends State<_FluencyPractice> {
  final _takes = <int, Take>{};

  Future<void> _onTake(int round, int minutes, Take take) async {
    final rate = roughRate(take);
    await widget.audio.store.save(
      contextType: 'fluency_432',
      contextId: '${widget.contextId}#r$round',
      take: take,
      extra: {'round': round, 'limitSec': minutes * 60, 'wordCount': rate.words, 'wpmApprox': rate.wpm},
    );
    if (mounted) setState(() => _takes[round] = take);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Panel(children: [
          EnText(widget.prompt, style: _en(context, size: 18, weight: FontWeight.w500)),
          const Text(S.fluencyHint),
        ]),
        for (final (i, m) in _FluencyPractice.rounds.indexed)
          _Panel(children: [
            Row(spacing: 12, children: [
              CircleAvatar(child: Text('${i + 1}')),
              Expanded(child: Text(S.fluencyRound(i + 1, m), style: Theme.of(context).textTheme.titleMedium)),
            ]),
            if (_takes[i + 1] case final t?) ...[
              ?_takeProblem(t),
              if (t.heardSomething)
                Text(S.roundResult(formatClock(t.durationSec.round()), roughRate(t).words, roughRate(t).wpm)),
            ],
            if (i > 0 && !_takes.containsKey(i))
              Text(S.roundLocked(i + 1), style: TextStyle(color: Theme.of(context).colorScheme.outline))
            else
              TakeButton(
                audio: widget.audio,
                maxSec: m * 60,
                label: _takes.containsKey(i + 1) ? S.repeat : S.record,
                onTake: (t) => _onTake(i + 1, m, t),
              ),
          ]),
      ]);
}

// ─── المهمة الختامية: تسجيل واحد طويل يُحفظ للتقييم بالمعايير ────────────

class _FinalTaskPractice extends StatefulWidget {
  const _FinalTaskPractice({required this.task, required this.audio, required this.contextId, this.onQueued});
  final Task task;
  final AudioDeps audio;
  final String contextId;
  final Future<void> Function(String recordingId, Take take)? onQueued;

  @override
  State<_FinalTaskPractice> createState() => _FinalTaskPracticeState();
}

class _FinalTaskPracticeState extends State<_FinalTaskPractice> {
  Take? _take;
  bool _queued = false;

  Future<void> _onTake(Take take) async {
    final rate = roughRate(take);
    final id = await widget.audio.store.save(
      contextType: 'task',
      contextId: widget.contextId,
      take: take,
      extra: {'promptEn': widget.task.promptEn, 'wordCount': rate.words, 'wpmApprox': rate.wpm},
    );
    final queue = take.heardSomething && widget.onQueued != null;
    if (queue) await widget.onQueued!(id, take);
    if (mounted) {
      setState(() {
        _take = take;
        _queued = queue;
      });
    }
  }

  @override
  Widget build(BuildContext context) => _Panel(children: [
        if (_take case final t?) ...[
          ?_takeProblem(t),
          if (t.heardSomething) ...[
            Text(S.youSaid, style: Theme.of(context).textTheme.labelLarge),
            EnText(t.transcript!, style: _en(context, size: 15)),
          ],
          _Note(icon: Icons.check_circle_outline, text: _queued ? S.taskQueued : S.finalTaskSaved),
        ],
        TakeButton(
          audio: widget.audio,
          maxSec: widget.audio.config.maxFinalTaskSec,
          label: _take == null ? S.finalTaskRecord : S.repeat,
          onTake: _onTake,
        ),
      ]);
}
