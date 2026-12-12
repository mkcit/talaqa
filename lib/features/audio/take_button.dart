import 'package:assessment_engine/assessment_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:session_engine/session_engine.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart';
import '../../core/audio/take_controller.dart';
import '../../core/ui/strings.dart';

/// زر التسجيل الموحّد: يضغطه المتعلم ليبدأ ويضغطه ليوقف، ويرى ما يُسمع أثناء الكلام.
class TakeButton extends StatefulWidget {
  const TakeButton({
    super.key,
    required this.audio,
    required this.onTake,
    this.maxSec,
    this.label = S.record,
    this.icon = Icons.mic_rounded,
    this.beforeStart,
    this.enabled = true,
    this.compact = false,
  });

  final AudioDeps audio;
  final Future<void> Function(Take take) onTake;
  final int? maxSec;
  final String label;
  final IconData icon;

  /// يُنفَّذ قبل فتح الميكروفون، مثل قراءة السؤال بصوت عالٍ.
  final Future<void> Function()? beforeStart;
  final bool enabled;
  final bool compact;

  @override
  State<TakeButton> createState() => _TakeButtonState();
}

class _TakeButtonState extends State<TakeButton> {
  late final TakeController _take = TakeController(
    recorder: widget.audio.recorder,
    recognizer: widget.audio.recognizer,
    config: widget.audio.config,
    maxSec: widget.maxSec ?? widget.audio.config.maxTakeSec,
  )..addListener(_changed);
  bool _preparing = false;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _take
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _preparing = true);
    try {
      await widget.beforeStart?.call();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _preparing = false);
    final take = await _take.start();
    if (take != null && mounted) await widget.onTake(take);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = widget.compact ? const Size(0, 44) : const Size.fromHeight(52);
    final Widget button = switch (_take.state) {
      TakeState.listening => FilledButton.icon(
          key: const ValueKey('take-stop'),
          style: FilledButton.styleFrom(minimumSize: size, backgroundColor: scheme.error, foregroundColor: scheme.onError),
          onPressed: _take.stop,
          icon: const Icon(Icons.stop_rounded),
          label: Text(S.stopRecording(formatClock(_take.elapsedSec))),
        ),
      TakeState.processing => OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: size),
          onPressed: null,
          icon: const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          label: const Text(S.processing),
        ),
      _ => FilledButton.tonalIcon(
          key: const ValueKey('take-start'),
          style: FilledButton.styleFrom(minimumSize: size),
          onPressed: widget.enabled && !_preparing ? _start : null,
          icon: Icon(_take.state == TakeState.failed ? Icons.refresh_rounded : widget.icon),
          label: Text(_take.state == TakeState.failed ? S.retry : widget.label),
        ),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, spacing: 6, children: [
      button,
      if (_take.state == TakeState.listening && _take.partial.isNotEmpty)
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(_take.partial, style: TextStyle(color: scheme.outline, fontStyle: FontStyle.italic)),
        ),
      if (_take.state == TakeState.failed) Text(S.micFailed, style: TextStyle(color: scheme.error)),
    ]);
  }
}

/// ألوان المطابقة: ثابتة حتى تبقى مفهومة في الوضعين الفاتح والداكن.
abstract final class MatchColors {
  static const matched = Color(0xFF2E7D32);
  static const substituted = Color(0xFFB26A00);
  static const missing = Color(0xFFC62828);
}

/// نص العبارة الأصلية ملوّناً كلمةً كلمة، مع ما سُمع مكان الكلمات المختلفة.
class AlignedWordsText extends StatelessWidget {
  const AlignedWordsText({super.key, required this.result, this.fontSize = 17});
  final AlignmentResult result;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    for (final (i, w) in result.words.indexed) {
      if (i > 0) spans.add(const TextSpan(text: ' '));
      spans.add(switch (w.status) {
        WordStatus.matched => TextSpan(
            text: w.reference,
            style: const TextStyle(color: MatchColors.matched, fontWeight: FontWeight.w600)),
        WordStatus.substituted => TextSpan(
            text: '${w.reference} (${w.heard})',
            style: const TextStyle(color: MatchColors.substituted, fontWeight: FontWeight.w600)),
        WordStatus.missing => TextSpan(
            text: w.reference,
            style: const TextStyle(
                color: MatchColors.missing, decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted)),
      });
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(TextSpan(style: TextStyle(fontSize: fontSize, height: 1.6), children: spans)),
    );
  }
}

class MatchLegend extends StatelessWidget {
  const MatchLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String label) => Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ]);
    return Wrap(spacing: 14, runSpacing: 4, children: [
      dot(MatchColors.matched, S.legendMatched),
      dot(MatchColors.substituted, S.legendSubstituted),
      dot(MatchColors.missing, S.legendMissing),
    ]);
  }
}

/// يقرأ عدد الكلمات المسموعة، وسرعة تقريبية (كلمة في الدقيقة) على مدة المحاولة كلها.
({int words, int wpm}) roughRate(Take take) {
  final words = (take.transcript ?? '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final wpm = take.durationSec <= 0 ? 0 : (words * 60 / take.durationSec).round();
  return (words: words, wpm: wpm);
}
