import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/ui/strings.dart';

/// زر صغير يعرض السرعة الحالية ويفتح لوحة ضبطها.
class SpeedButton extends StatelessWidget {
  const SpeedButton({super.key, required this.audio});
  final AudioDeps audio;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
        valueListenable: audio.rate,
        builder: (context, v, _) => OutlinedButton.icon(
          key: const ValueKey('speed-button'),
          onPressed: () => showSpeedSheet(context, audio),
          icon: const Icon(Icons.speed_rounded),
          label: Text('×${_fmt(v)}', textDirection: TextDirection.ltr),
        ),
      );
}

/// 1.00 ← «1»، و1.40 ← «1.4»، و1.35 كما هي.
String _fmt(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

Future<void> showSpeedSheet(BuildContext context, AudioDeps audio) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SpeedPanel(audio: audio),
    );

/// لوحة ضبط السرعة: منزلق، والسرعة بالكلمات، وتجربة فورية.
class SpeedPanel extends StatelessWidget {
  const SpeedPanel({super.key, required this.audio});
  final AudioDeps audio;

  @override
  Widget build(BuildContext context) {
    final r = audio.rate;
    final theme = Theme.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: r,
      builder: (context, v, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
          Text(S.speechSpeed, style: theme.textTheme.titleLarge),
          Text(S.speedValue(_fmt(v), r.wpm(audio.profile.wpm)),
              key: const ValueKey('speed-value'), style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
          Row(children: [
            Text(S.slower, style: theme.textTheme.labelMedium),
            Expanded(
              // المنزلق من اليسار إلى اليمين كالأرقام: الأبطأ يساراً.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Slider(
                  key: const ValueKey('speed-slider'),
                  value: v,
                  min: r.min,
                  max: r.max,
                  divisions: ((r.max - r.min) / r.step).round(),
                  label: '×${_fmt(v)}',
                  onChanged: r.set,
                ),
              ),
            ),
            Text(S.faster, style: theme.textTheme.labelMedium),
          ]),
          Text(S.speedStageNote, style: theme.textTheme.bodySmall),
          Row(spacing: 8, children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => audio.speaker.speak(audio.config.rateSampleText),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text(S.tryIt),
              ),
            ),
            OutlinedButton(onPressed: v == 1.0 ? null : () => r.set(1.0), child: const Text(S.stageSpeed)),
          ]),
        ]),
      ),
    );
  }
}
