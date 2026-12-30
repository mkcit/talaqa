import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../../core/audio/take_controller.dart';
import '../../core/db/event_log.dart';
import '../../core/providers.dart';
import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import 'kids_data.dart';
import 'kids_widgets.dart';

/// جولة قصيرة: نشاط واحد، أو نشاطان متتابعان للصغار (صور ثم «أين القطة؟»).
class KidsRoundScreen extends ConsumerStatefulWidget {
  const KidsRoundScreen({
    super.key,
    required this.content,
    required this.theme,
    required this.group,
    required this.activities,
    this.little = false,
  });

  final KidsContent content;
  final KidsTheme theme;
  final KidsGroup group;
  final List<KidsActivity> activities;
  final bool little;

  @override
  ConsumerState<KidsRoundScreen> createState() => _KidsRoundScreenState();
}

class _KidsRoundScreenState extends ConsumerState<KidsRoundScreen> {
  final _random = Random();
  final _clock = Stopwatch();
  late KidsVoice _voice = ref.read(kidsVoiceProvider);

  // تُقرأ مبكراً لأن تسجيل الجولة المقطوعة يحدث عند إغلاق الشاشة.
  late final EventLog _log = ref.read(eventLogProvider);
  String? _learnerId;

  List<KidsWord> _words = const [];
  int _activity = 0;
  int _index = 0;
  final _missed = <String>{};
  bool _finished = false;
  bool _star = false;

  KidsActivity get _current => widget.activities[_activity];

  @override
  void initState() {
    super.initState();
    // تهيئة الحقلين المؤجلين الآن لا عند الإغلاق.
    _log;
    _voice;
    _start();
  }

  Future<void> _start() async {
    _learnerId = await ref.read(learnerIdProvider.future);
    final progress = await ref.read(kidsProgressProvider.future);
    // فُتحت الجولة قبل أن يجهز الصوت: ننتظره، وإن تعذّر نكمل بلا صوت.
    if (_voice.audio == null) {
      try {
        _voice = KidsVoice(await ref.read(audioDepsProvider.future));
      } catch (_) {}
    }
    final words = pickWords(widget.theme.words, widget.group.wordsPerRound, progress);
    // أصوات الموضوع كله، لأن الخيارات الخاطئة تُنطق أيضاً عند الصغار.
    unawaited(
      _voice.prefetch([
        for (final w in widget.theme.words) ...[w.en, ?w.question, ?w.sentence(widget.group.sentence)],
        ...widget.content.praise,
        widget.content.done,
      ]),
    );
    if (!mounted) return;
    setState(() {
      _words = words;
      _activity = 0;
      _index = 0;
      _missed.clear();
      _finished = false;
      _star = false;
    });
    _clock
      ..reset()
      ..start();
  }

  Future<void> _record({required bool completed}) async {
    final learner = _learnerId;
    if (learner == null || _words.isEmpty) return;
    final done = completed ? _words : _words.take(_index).toList();
    final right = done.where((w) => !_missed.contains(w.id)).length;
    _star = completed && right >= done.length * widget.content.starAt;
    final elapsed = min(_clock.elapsed.inSeconds, widget.content.maxRoundSec);
    _clock.reset();
    if (!completed && done.isEmpty) return;
    await logKidsRound(
      _log,
      learnerId: learner,
      themeId: widget.theme.id,
      activity: _current,
      words: done,
      missed: {..._missed},
      completed: completed,
      star: _star,
      elapsedSec: elapsed,
    );
  }

  Future<void> _next({required bool firstTry}) async {
    if (!firstTry) _missed.add(_words[_index].id);
    if (_index + 1 < _words.length) {
      setState(() => _index++);
      return;
    }
    await _record(completed: true);
    if (!mounted) return;
    if (_activity + 1 < widget.activities.length) {
      setState(() {
        _activity++;
        _index = 0;
        _missed.clear();
        _words = [..._words]..shuffle(_random);
      });
      return;
    }
    setState(() => _finished = true);
    unawaited(_voice.say(widget.content.done));
  }

  @override
  void dispose() {
    if (!_finished) unawaited(_record(completed: false));
    unawaited(_voice.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: kidsTheme(context, widget.theme.colour),
    child: Builder(
      builder: (context) {
        final c = Theme.of(context).colorScheme;
        final steps = _words.length * widget.activities.length;
        final at = _finished ? steps : _activity * _words.length + _index;
        return Listener(
          onPointerUp: (_) => _voice.unlock(),
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      children: [
                        Row(
                          spacing: 12,
                          children: [
                            IconButton.filledTonal(
                              tooltip: S.kidsBack,
                              iconSize: 30,
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.home_rounded),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: steps == 0 ? 0 : at / steps,
                                  minHeight: 14,
                                  backgroundColor: c.surfaceContainerHighest,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // الصغير لا يقرأ: صوته وصورته يكفيان. ومن يقرأ يعرف ماذا يفعل ولماذا.
                        if (!widget.little && !_finished && _words.isNotEmpty) ...[
                          Text(
                            S.kidsHow(_current.name),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(S.kidsWhy(_current.name), textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                        ],
                        Expanded(child: _words.isEmpty ? const SizedBox.shrink() : _body()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _body() {
    if (_finished) {
      return _Finish(
        little: widget.little,
        star: _star,
        onAgain: () {
          ref.invalidate(kidsProgressProvider);
          _start();
        },
      );
    }
    final word = _words[_index];
    final key = ValueKey('${_current.name}-${word.id}');
    return switch (_current) {
      KidsActivity.look => _Look(
        key: key,
        word: word,
        voice: _voice,
        little: widget.little,
        sentence: word.sentence(widget.group.sentence),
        onNext: () => _next(firstTry: true),
      ),
      KidsActivity.listen || KidsActivity.read => _Choose(
        key: key,
        word: word,
        options: choicesFor(word, widget.theme.words, widget.group.choices, _random),
        voice: _voice,
        read: _current == KidsActivity.read,
        little: widget.little,
        praise: widget.content.praise[_index % widget.content.praise.length],
        onDone: (firstTry) => _next(firstTry: firstTry),
      ),
      KidsActivity.spell => _Spell(
        key: key,
        word: word,
        voice: _voice,
        random: _random,
        onDone: (firstTry) => _next(firstTry: firstTry),
      ),
      KidsActivity.say => _Say(
        key: key,
        word: word,
        voice: _voice,
        text: widget.group.sentence == 'long' ? word.long : word.en,
        onNext: () => _next(firstTry: true),
      ),
    };
  }
}

/// بطاقة صورة كبيرة تملأ المساحة المتاحة.
class _BigPicture extends StatelessWidget {
  const _BigPicture({required this.word, required this.onTap});
  final KidsWord word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = min(box.maxWidth, box.maxHeight);
      return Center(
        child: KidsTap(
          label: word.ar,
          radius: 40,
          onTap: onTap,
          child: Ink(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Center(child: KidsPicture(word.img, size: side * .74)),
          ),
        ),
      );
    },
  );
}

class _HearButton extends StatelessWidget {
  const _HearButton({required this.onPressed, this.big = false});
  final VoidCallback onPressed;
  final bool big;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: S.kidsHearAgain,
    iconSize: big ? 52 : 34,
    padding: EdgeInsets.all(big ? 18 : 12),
    onPressed: onPressed,
    icon: const Icon(Icons.volume_up_rounded),
  );
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onPressed, this.iconOnly = false});
  final VoidCallback? onPressed;

  /// للصغار سهم كبير بلا كلام.
  final bool iconOnly;

  @override
  Widget build(BuildContext context) => iconOnly
      ? IconButton.filled(
          tooltip: S.kidsNext,
          iconSize: 56,
          padding: const EdgeInsets.all(18),
          onPressed: onPressed,
          icon: const Icon(Icons.arrow_forward_rounded),
        )
      : FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: onPressed,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 28),
          label: const Text(S.kidsNext, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        );
}

/// صور وكلمات: يسمع الاسم عند ظهور الصورة وعند كل لمسة.
class _Look extends StatefulWidget {
  const _Look({
    super.key,
    required this.word,
    required this.voice,
    required this.little,
    required this.sentence,
    required this.onNext,
  });
  final KidsWord word;
  final KidsVoice voice;
  final bool little;
  final String? sentence;
  final VoidCallback onNext;

  @override
  State<_Look> createState() => _LookState();
}

class _LookState extends State<_Look> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.voice.say(widget.word.en));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final w = widget.word;
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: _BigPicture(word: w, onTap: () => widget.voice.say(w.en)),
        ),
        EnText(
          w.en,
          center: true,
          style: (widget.little ? t.headlineMedium : t.displaySmall)?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (!widget.little) Text(w.ar, style: t.titleLarge),
        if (widget.sentence case final s?)
          Row(
            textDirection: TextDirection.ltr,
            spacing: 10,
            children: [
              _HearButton(onPressed: () => widget.voice.say(s)),
              Expanded(child: EnText(s, style: t.titleLarge)),
            ],
          ),
        _NextButton(iconOnly: widget.little, onPressed: widget.onNext),
      ],
    );
  }
}

/// أسمع وأختار، أو أقرأ وأختار. الصورة الخاطئة تبهت وتُسمّى، ثم يحاول مرة أخرى؛ لا صوت خطأ ولا لون أحمر.
class _Choose extends StatefulWidget {
  const _Choose({
    super.key,
    required this.word,
    required this.options,
    required this.voice,
    required this.read,
    required this.little,
    required this.praise,
    required this.onDone,
  });
  final KidsWord word;
  final List<KidsWord> options;
  final KidsVoice voice;
  final bool read;
  final bool little;
  final String praise;
  final ValueChanged<bool> onDone;

  @override
  State<_Choose> createState() => _ChooseState();
}

class _ChooseState extends State<_Choose> {
  // الترتيب يثبت طوال السؤال وإن أُعيد بناء الشاشة.
  late final _options = widget.options;
  final _tried = <String>{};
  bool _right = false;

  String get _ask => widget.little ? (widget.word.question ?? widget.word.en) : widget.word.en;

  @override
  void initState() {
    super.initState();
    if (!widget.read) unawaited(widget.voice.say(_ask));
  }

  Future<void> _pick(KidsWord w) async {
    if (_right || _tried.contains(w.id)) return;
    if (w.id == widget.word.id) {
      setState(() => _right = true);
      await widget.voice.say(w.en);
      if (!mounted) return;
      if (_tried.isEmpty) await widget.voice.say(widget.praise);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (mounted) widget.onDone(_tried.isEmpty);
      return;
    }
    setState(() => _tried.add(w.id));
    // يسمع اسم ما لمسه، فيتعلّم من المحاولة، ثم يُعاد السؤال.
    await widget.voice.say(w.en);
    if (mounted && !_right && !widget.read && _tried.last == w.id) await widget.voice.say(_ask);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Column(
      spacing: 14,
      children: [
        if (widget.read) ...[
          Text(S.kidsPickRead, style: theme.textTheme.titleMedium),
          EnText(
            widget.word.en,
            center: true,
            style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ] else ...[
          if (!widget.little) Text(S.kidsPickHeard, style: theme.textTheme.titleMedium),
          _HearButton(big: true, onPressed: () => widget.voice.say(_ask)),
        ],
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const gap = 14.0;
              final n = _options.length;
              // أكبر مربع يتسع لكل الخيارات، في صف أو عمود أو شبكة حسب شكل الشاشة.
              var side = 0.0, columns = 1;
              for (var cols = 1; cols <= n; cols++) {
                final rows = (n / cols).ceil();
                final s = min((box.maxWidth - gap * (cols - 1)) / cols, (box.maxHeight - gap * (rows - 1)) / rows);
                if (s > side) (side, columns) = (s, cols);
              }
              side = side.floorToDouble();
              return Center(
                child: SizedBox(
                  width: side * columns + gap * (columns - 1) + 1,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final o in _options)
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: _tried.contains(o.id) || (_right && o.id != widget.word.id) ? .3 : 1,
                          child: KidsTap(
                            label: o.ar,
                            onTap: _tried.contains(o.id) ? null : () => _pick(o),
                            child: Ink(
                              width: side,
                              height: side,
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: _right && o.id == widget.word.id ? c.primary : Colors.transparent,
                                  width: 6,
                                ),
                              ),
                              child: Center(child: KidsPicture(o.img, size: side * .7)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// تركيب الكلمة من حروفها. الحرف في غير مكانه لا يُقبل ويبقى في مكانه ليُجرَّب بعد ذلك.
class _Spell extends StatefulWidget {
  const _Spell({super.key, required this.word, required this.voice, required this.random, required this.onDone});
  final KidsWord word;
  final KidsVoice voice;
  final Random random;
  final ValueChanged<bool> onDone;

  @override
  State<_Spell> createState() => _SpellState();
}

class _SpellState extends State<_Spell> {
  late final List<String> _letters = widget.word.en.split('');
  late final List<String> _tiles = _shuffled();
  final _used = <int>{};
  int _mistakes = 0;
  int? _wrong;

  List<String> _shuffled() {
    final l = [..._letters];
    // لا تظهر الحروف مرتبة جاهزة.
    for (var i = 0; i < 5 && l.join() == widget.word.en; i++) {
      l.shuffle(widget.random);
    }
    return l;
  }

  bool get _complete => _used.length == _letters.length;

  @override
  void initState() {
    super.initState();
    unawaited(widget.voice.say(widget.word.en));
  }

  Future<void> _tap(int i) async {
    if (_complete || _used.contains(i)) return;
    if (_tiles[i] != _letters[_used.length]) {
      setState(() {
        _mistakes++;
        _wrong = i;
      });
      return;
    }
    setState(() {
      _used.add(i);
      _wrong = null;
    });
    if (!_complete) return;
    await widget.voice.say(widget.word.en);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // خطأ واحد في الترتيب مقبول؛ أكثر من ذلك تعود الكلمة في جولة قادمة.
    if (mounted) widget.onDone(_mistakes <= 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    Widget box(String ch, {required Color color, required Color on, double size = 52}) => Ink(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Center(
        child: Text(
          ch,
          style: TextStyle(fontSize: size * .56, fontWeight: FontWeight.w700, color: on),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, area) {
        // ثماني خانات (elephant) تتسع لها شاشة الهاتف في سطر واحد.
        final slot = min(56.0, (area.maxWidth - 6 * (_letters.length - 1)) / _letters.length);
        return Column(
          spacing: 14,
          children: [
            Text(S.kidsSpellAsk, style: theme.textTheme.titleMedium),
            Expanded(
              child: _BigPicture(word: widget.word, onTap: () => widget.voice.say(widget.word.en)),
            ),
            Text(widget.word.ar, style: theme.textTheme.titleLarge),
            Row(
              textDirection: TextDirection.ltr,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                for (final (i, l) in _letters.indexed)
                  Container(
                    width: slot,
                    height: slot,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < _used.length ? c.primaryContainer : null,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: i == _used.length ? c.primary : c.outlineVariant, width: 2),
                    ),
                    child: Text(
                      i < _used.length ? l : '',
                      style: TextStyle(fontSize: slot * .56, fontWeight: FontWeight.w700, color: c.onPrimaryContainer),
                    ),
                  ),
              ],
            ),
            Wrap(
              textDirection: TextDirection.ltr,
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, l) in _tiles.indexed)
                  Opacity(
                    opacity: _used.contains(i) ? 0 : (_wrong == i ? .45 : 1),
                    child: KidsTap(
                      label: l,
                      radius: 14,
                      onTap: _used.contains(i) ? null : () => _tap(i),
                      child: box(l, color: c.primary, on: c.onPrimary, size: 60),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// أقول وأسمع صوتي: يقارن الطفل بنفسه. لا تعرّف آلي (يخطئ مع أصوات الأطفال فيحبطهم)، ولا حفظ ولا إرسال.
class _Say extends ConsumerStatefulWidget {
  const _Say({super.key, required this.word, required this.voice, required this.text, required this.onNext});
  final KidsWord word;
  final KidsVoice voice;
  final String text;
  final VoidCallback onNext;

  @override
  ConsumerState<_Say> createState() => _SayState();
}

class _SayState extends ConsumerState<_Say> {
  TakeController? _take;
  Take? _mine;

  @override
  void initState() {
    super.initState();
    unawaited(widget.voice.say(widget.text));
    final audio = ref.read(audioDepsProvider).value;
    if (audio != null) {
      _take = TakeController(
        recorder: audio.recorder,
        recognizer: const NoRecognizer(),
        config: audio.config,
        maxSec: audio.config.maxTakeSec,
      )..addListener(_changed);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _take
      ?..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  Future<void> _recordTap() async {
    final t = _take;
    if (t == null) return;
    if (t.state == TakeState.listening) return t.stop();
    await widget.voice.stop();
    final take = await t.start();
    if (!mounted || take == null) return;
    setState(() => _mine = take);
    await _playMine();
  }

  Future<void> _playMine() async {
    final wav = _mine?.wav;
    if (wav != null) await widget.voice.playWav(wav);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = _take?.state ?? TakeState.failed;
    final listening = state == TakeState.listening;
    final failed = state == TakeState.failed;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: _BigPicture(word: widget.word, onTap: () => widget.voice.say(widget.text)),
        ),
        EnText(
          widget.text,
          center: true,
          style: (widget.text == widget.word.en ? theme.textTheme.displaySmall : theme.textTheme.headlineSmall)
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 14,
          children: [
            _HearButton(onPressed: listening ? () {} : () => widget.voice.say(widget.text)),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(170, 68)),
              onPressed: _take == null || state == TakeState.processing ? null : _recordTap,
              icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded, size: 32),
              label: Text(listening ? S.kidsStop : S.kidsRecord, style: const TextStyle(fontSize: 18)),
            ),
            if (_mine?.wav != null)
              IconButton.filledTonal(
                tooltip: S.kidsMyVoice,
                iconSize: 34,
                padding: const EdgeInsets.all(12),
                onPressed: listening ? null : _playMine,
                icon: const Icon(Icons.record_voice_over_rounded),
              ),
          ],
        ),
        Text(
          failed ? S.kidsMicFailed : S.kidsNotSaved,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        _NextButton(onPressed: listening ? null : widget.onNext),
      ],
    );
  }
}

/// نهاية الجولة: احتفال قصير، ثم جولة أخرى أو رجوع. لا انتقال تلقائي، فتنتهي الجولة فعلاً.
class _Finish extends StatelessWidget {
  const _Finish({required this.little, required this.star, required this.onAgain});
  final bool little;
  final bool star;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final still = MediaQuery.disableAnimationsOf(context);
    void home() => Navigator.of(context).pop();
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 18,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : .3, end: 1),
              duration: Duration(milliseconds: still ? 0 : 700),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: KidsPicture(little || !star ? 'party' : 'star', size: 200),
            ),
            if (!little) ...[
              Text(S.kidsRoundDone, style: t.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(star ? S.kidsStarWon : S.kidsAlmost, style: t.titleLarge),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                if (little) ...[
                  IconButton.filledTonal(
                    tooltip: S.kidsPlayAgain,
                    iconSize: 56,
                    padding: const EdgeInsets.all(20),
                    onPressed: onAgain,
                    icon: const Icon(Icons.replay_rounded),
                  ),
                  IconButton.filled(
                    tooltip: S.kidsBack,
                    iconSize: 56,
                    padding: const EdgeInsets.all(20),
                    onPressed: home,
                    icon: const Icon(Icons.home_rounded),
                  ),
                ] else ...[
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size(140, 60)),
                    onPressed: onAgain,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text(S.kidsPlayAgain, style: TextStyle(fontSize: 18)),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(140, 60)),
                    onPressed: home,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text(S.kidsBack, style: TextStyle(fontSize: 18)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
