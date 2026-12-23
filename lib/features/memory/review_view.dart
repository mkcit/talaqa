import 'package:assessment_engine/assessment_engine.dart' show matchRatio;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_engine/memory_engine.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../../core/ui/en_text.dart';
import '../audio/take_button.dart';
import '../../core/ui/strings.dart';
import 'memory_providers.dart';

/// مراجعة البطاقات المستحقة واحدة واحدة. تُستعمل في خطوة "إحماء الذاكرة"
/// وفي قسم "المراجعة".
///
/// على الحاسوب: المسافة أو Enter تُظهر الإجابة، والأرقام 1–4 تقيّم.
class ReviewSessionView extends StatefulWidget {
  const ReviewSessionView({
    super.key,
    required this.deps,
    required this.stageCode,
    required this.limit,
    this.audio,
    this.onEmpty,
    this.now = _utcNow,
  });

  /// يُستدعى إن لم يكن هناك ما يُراجع (في الجلسة: تُتخطى الخطوة).
  final VoidCallback? onEmpty;

  final MemoryDeps deps;
  final String stageCode;

  /// أقصى عدد بطاقات، حسب وقت الخطوة.
  final int limit;

  /// إن توفّر: بطاقات الإنتاج تُقال بالصوت ويُقترح تقييمها.
  final AudioDeps? audio;
  final DateTime Function() now;

  static DateTime _utcNow() => DateTime.now().toUtc();

  @override
  State<ReviewSessionView> createState() => _ReviewSessionViewState();
}

class _ReviewSessionViewState extends State<ReviewSessionView> {
  List<StudyCard>? _queue;
  int _index = 0;
  int _done = 0;
  bool _revealed = false;
  bool _hint = false;
  bool _saving = false;

  /// اقتراح التقييم من نطق المتعلم، ونسبة ما طابق من العبارة.
  Rating? _suggested;
  int? _matchPct;
  Take? _take;
  final _watch = Stopwatch();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool _failed = false;

  Future<void> _load() async {
    try {
      await _loadQueue();
    } catch (_) {
      // خطأ في الإعدادات أو البيانات: رسالة بدل انتظار لا ينتهي، والجلسة تكمل بـ«التالي».
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _loadQueue() async {
    final d = widget.deps;
    final cards = await d.store.allCards();
    final logs = await d.store.reviewLogs();
    final now = widget.now();
    final counts = countReviews(cards, logs, d.config, widget.stageCode, now);
    final queue = buildReviewQueue(cards, now: now, newAllowed: counts.newToday, config: d.config, limit: widget.limit);
    if (!mounted) return;
    setState(() => _queue = queue);
    if (queue.isEmpty) widget.onEmpty?.call();
    _watch.start();
  }

  StudyCard? get _card => _queue != null && _index < _queue!.length ? _queue![_index] : null;

  void _reveal() {
    if (_card == null || _revealed) return;
    setState(() => _revealed = true);
  }

  Future<void> _rate(Rating rating) async {
    final card = _card;
    if (card == null || !_revealed || _saving) return;
    setState(() => _saving = true);
    final r = widget.deps.scheduler.review(card, rating, at: widget.now(), durationMs: _watch.elapsedMilliseconds);
    await widget.deps.store.saveReview(r.card, r.log);
    if (!mounted) return;
    setState(() {
      // "نسيت" تعيد البطاقة إلى آخر الطابور لتظهر مرة أخرى في الجلسة نفسها.
      if (rating == Rating.again) _queue!.add(r.card);
      _index++;
      _done++;
      _revealed = false;
      _hint = false;
      _saving = false;
      _suggested = null;
      _matchPct = null;
      _take = null;
    });
    _watch
      ..reset()
      ..start();
  }

  Future<void> _onVoice(StudyCard card, Take take) async {
    final audio = widget.audio!;
    double? ratio;
    Rating? suggested;
    if (take.transcript != null) {
      ratio = take.heardSomething ? matchRatio(card.answerEn ?? '', take.transcript!) : 0;
      suggested = suggestRating(
        matchRatio: ratio,
        latencySec: take.firstWordSec ?? take.durationSec,
        config: widget.deps.config.voice,
      );
    }
    await audio.store.save(contextType: 'card', contextId: card.id, take: take, extra: {
      'answerEn': card.answerEn,
      'matchRatio': ratio,
      'suggestedRating': suggested?.name,
    });
    if (!mounted || _card?.id != card.id) return;
    setState(() {
      _take = take;
      _suggested = suggested;
      _matchPct = ratio == null ? null : (ratio * 100).round();
      if (suggested != null) _revealed = true;
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.space || e.logicalKey == LogicalKeyboardKey.enter) {
      _reveal();
      return KeyEventResult.handled;
    }
    final keys = {
      LogicalKeyboardKey.digit1: Rating.again,
      LogicalKeyboardKey.digit2: Rating.hard,
      LogicalKeyboardKey.digit3: Rating.good,
      LogicalKeyboardKey.digit4: Rating.easy,
    };
    final rating = keys[e.logicalKey];
    if (rating != null && _revealed) {
      _rate(rating);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final queue = _queue;
    if (_failed) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text(S.reviewLoadFailed, textAlign: TextAlign.center)));
    }
    if (queue == null) return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    final card = _card;
    if (card == null) {
      return _Message(
        icon: _done > 0 ? Icons.check_circle_rounded : Icons.style_outlined,
        text: _done > 0 ? S.reviewsDone(_done) : S.noReviewsNow,
      );
    }
    final theme = Theme.of(context);
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
        Row(children: [
          Chip(label: Text(card.type.labelAr)),
          const Spacer(),
          Text(S.reviewProgress(_index + 1, queue.length), style: theme.textTheme.bodyMedium),
        ]),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: _CardFace(
              card: card,
              revealed: _revealed,
              hint: _hint,
              onHint: () => setState(() => _hint = true),
              onListen: widget.audio == null ? null : (text) => widget.audio!.speaker.speak(text),
            ),
          ),
        ),
        if (!_revealed && widget.audio != null && card.type == CardType.produce && card.answerEn != null)
          TakeButton(
            key: ValueKey('voice-${card.id}-$_index'),
            audio: widget.audio!,
            label: S.sayIt,
            onTake: (t) => _onVoice(card, t),
          ),
        if (_take case final t? when t.transcript == null) Text(S.noRecognizer, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        if (_revealed && _take != null && _take!.heardSomething) ...[
          EnText('${S.youSaid} ${_take!.transcript}', style: theme.textTheme.bodyMedium),
          if (_matchPct case final p?) Text(S.matchPct(p), textAlign: TextAlign.center, style: theme.textTheme.labelLarge),
        ],
        if (_revealed && _take != null && _take!.transcript != null && !_take!.heardSomething)
          Text(S.heardNothing, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        if (!_revealed)
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: _reveal,
            child: const Text(S.showAnswer, style: TextStyle(fontSize: 17)),
          )
        else ...[
          Text(S.howWasIt, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
          _RatingRow(
            preview: widget.deps.scheduler.preview(card, at: widget.now()),
            suggested: _suggested,
            onRate: _saving ? null : _rate,
          ),
        ],
        Text(S.keyboardHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
      ]),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.card, required this.revealed, required this.hint, required this.onHint, this.onListen});
  final StudyCard card;
  final bool revealed;
  final bool hint;
  final VoidCallback onHint;
  final void Function(String text)? onListen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final big = theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.4);
    final en = theme.textTheme.titleLarge?.copyWith(height: 1.5);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    final (front, instruction) = switch (card.type) {
      CardType.produce => (Text(card.promptAr ?? '', style: big, textAlign: TextAlign.center), S.sayInEnglish),
      CardType.recognize => (EnText(card.promptEn ?? '', style: big), S.whatDoesItMean),
      CardType.cloze => (EnText(card.promptEn ?? '', style: en), S.completeSentence),
      CardType.fix => (EnText(card.promptEn ?? '', style: en), S.fixSentence),
    };
    final hintText = card.type == CardType.cloze ? card.promptAr : card.hintEn;

    return Column(spacing: 12, children: [
      front,
      Text(instruction, style: muted),
      if (!revealed && hintText != null)
        hint
            ? (card.type == CardType.cloze ? Text(hintText, style: muted) : EnText(hintText, style: muted))
            : TextButton.icon(onPressed: onHint, icon: const Icon(Icons.lightbulb_outline), label: const Text(S.showHint)),
      if (revealed) ...[
        const Divider(),
        if (card.answerEn != null)
          Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: EnText(card.answerEn!, style: en?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600))),
            if (onListen != null)
              IconButton(tooltip: S.listen, onPressed: () => onListen!(card.answerEn!), icon: const Icon(Icons.volume_up_rounded)),
          ]),
        if (card.answerAr != null) Text(card.answerAr!, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
        if (card.type == CardType.produce && card.hintEn != null && card.answerEn != null)
          EnText(fillBlank(card.hintEn!, card.answerEn!), style: muted),
      ],
    ]);
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.preview, required this.onRate, this.suggested});
  final Map<Rating, Duration> preview;

  /// يُبرَز بدلاً من «جيد» حين يأتي اقتراح من النطق.
  final Rating? suggested;
  final void Function(Rating)? onRate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(spacing: 8, children: [
      for (final r in Rating.values)
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              backgroundColor: r == (suggested ?? Rating.good) ? scheme.primaryContainer : null,
            ),
            onPressed: onRate == null ? null : () => onRate!(r),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(r.labelAr, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(S.interval(preview[r]!), style: Theme.of(context).textTheme.bodySmall),
              if (r == suggested) Text(S.suggested, style: Theme.of(context).textTheme.labelSmall),
            ]),
          ),
        ),
    ]);
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
}
