import 'dart:async';
import 'dart:typed_data';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../evaluation/evaluation_providers.dart';
import '../memory/memory_providers.dart';
import '../session/session_providers.dart';
import '../streak/streak.dart';
import '../family/stats_widgets.dart';
import 'charts.dart';
import 'progress_data.dart';

class ProgressData {
  const ProgressData({
    required this.history,
    required this.config,
    required this.before,
    required this.after,
    required this.audio,
  });
  final LevelHistory history;
  final AssessmentConfig config;
  final RecordingRow? before;
  final RecordingRow? after;
  final Future<Uint8List?> Function(String recordingId) audio;
}

final progressRepositoryProvider = FutureProvider<ProgressRepository>(
  (ref) async => ProgressRepository(ref.watch(databaseProvider), await ref.watch(learnerIdProvider.future)),
);

/// يُحسب من السجل في كل مرة: لا جدول مشتق يتأخر عن الإعدادات (FR-32).
final progressProvider = FutureProvider<ProgressData>((ref) async {
  final repo = await ref.watch(progressRepositoryProvider.future);
  final config = await ref.watch(assessmentConfigProvider.future);
  final evaluations = await (await ref.watch(evaluationStoreProvider.future)).done();
  final recordings = await repo.recordings();
  final days = buildDaySamples(
    metrics: await repo.metrics(),
    evaluations: [for (final e in evaluations) aiScoreOf(e)],
    recordings: recordings,
    config: config,
  );
  final ba = beforeAfter(recordings);
  return ProgressData(
    history: computeLevelHistory(days, config),
    config: config,
    before: ba.before,
    after: ba.after,
    audio: repo.audio,
  );
});

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    // كل فتح للتبويب يعيد الحساب من السجل: الجلسة أو التقييم الأخير يظهر فوراً.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(progressProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(S.navProgress)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(progressProvider.future),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (state) {
              AsyncData(:final value) => ProgressView(
                data: value,
                header: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [MyTrainingSummary(), _ActivitySummary()],
                ),
              ),
              AsyncError() => const Center(child: Text(S.failed)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ),
      ),
    );
  }
}

/// ما أنجزه المتعلم، ظاهر من اليوم الأول قبل أي تسجيل صوتي.
final activitySummaryProvider = FutureProvider<({int lessons, int activeDays, int best, int cards})>((ref) async {
  ref.watch(homeStateProvider);
  final lessons = (await (await ref.watch(sessionStoreProvider.future)).completedLessonIds()).length;
  final days = await ref.watch(activeDaysProvider.future);
  final streak = await ref.watch(streakProvider.future);
  final cards = (await (await ref.watch(memoryDepsProvider.future)).store.allCards()).length;
  return (lessons: lessons, activeDays: days.length, best: streak.best, cards: cards);
});

class _ActivitySummary extends ConsumerWidget {
  const _ActivitySummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(activitySummaryProvider).value;
    if (s == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    Widget tile(IconData icon, String value, String label) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            spacing: 4,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(S.whatYouDid, style: theme.textTheme.titleMedium),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tile(Icons.check_circle_outline_rounded, '${s.lessons}', S.statLessons),
                tile(Icons.calendar_month_outlined, '${s.activeDays}', S.statDays),
                tile(Icons.local_fire_department_outlined, '${s.best}', S.statBest),
                tile(Icons.style_outlined, '${s.cards}', S.statCards),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressView extends StatelessWidget {
  const ProgressView({super.key, required this.data, this.header});
  final ProgressData data;

  /// يظهر أول القائمة دائماً (ملخص الإنجاز)، حتى قبل أول تسجيل.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final h = data.history;
    final theme = Theme.of(context);
    if (h.days.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ?header,
          const SizedBox(height: 12),
          Icon(Icons.insights_outlined, size: 48, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          const Text(S.progressEmpty, textAlign: TextAlign.center),
        ],
      );
    }
    final last = h.days.last;
    final latest = h.latest;
    final reviewed = last.needsReview;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ?header,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Text(S.yourLevel, style: theme.textTheme.titleMedium),
                if (latest case DayLevel(reading: final r?)) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: 12,
                    children: [
                      Text(
                        r.value.toStringAsFixed(data.config.displayDecimals),
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(S.level(r.stageCode), textDirection: TextDirection.ltr, style: theme.textTheme.titleLarge),
                    ],
                  ),
                  if (r.progressInStage case final p?) ...[
                    LinearProgressIndicator(value: p),
                    Text(S.inStage(r.stageCode, (p * 100).round())),
                  ],
                  Text(S.confidenceLabel(latest.confidence.labelAr)),
                  if (latest.confidence == Confidence.low) Text(S.lowConfidenceHint, style: theme.textTheme.bodySmall),
                  if (latest.weakest case final w?) Text(S.weakestHint(w.labelAr), style: theme.textTheme.bodyMedium),
                ] else ...[
                  const Text(S.levelPending),
                  Text(
                    last.missing.map((d) => d.labelAr).join('، '),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(S.levelPendingHow, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(S.dimensionsNow, style: theme.textTheme.titleMedium),
                Center(
                  child: RadarChart(current: h.current, baseline: h.days.length > 1 ? h.days.first.smoothed : null),
                ),
                if (h.days.length > 1)
                  Text(S.radarLegend, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                for (final d in Dimension.values)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(d.labelAr),
                    subtitle: reviewed.contains(d) ? const Text(S.needsReview) : null,
                    trailing: Text(
                      h.current[d]?.toStringAsFixed(2) ?? '—',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if ([
              for (final d in h.days)
                if (d.level != null) d,
            ]
            case final points when points.length >= 2)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(S.levelOverTime, style: theme.textTheme.titleMedium),
                  LevelCurve(
                    points: [for (final p in points) (p.day, p.level!.shown)],
                    stages: [for (final s in data.config.stages) (code: s.code, min: s.min)],
                  ),
                ],
              ),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(S.beforeAfter, style: theme.textTheme.titleMedium),
                if (data.before case final b? when data.after != null) ...[
                  const Text(S.beforeAfterHint),
                  _ClipPlayer(row: b, label: S.before, load: data.audio),
                  _ClipPlayer(row: data.after!, label: S.after, load: data.audio),
                ] else
                  const Text(S.beforeAfterWaiting),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// يشغّل تسجيلاً من القاعدة.
class _ClipPlayer extends StatefulWidget {
  const _ClipPlayer({required this.row, required this.label, required this.load});
  final RecordingRow row;
  final String label;
  final Future<Uint8List?> Function(String) load;

  @override
  State<_ClipPlayer> createState() => _ClipPlayerState();
}

class _ClipPlayerState extends State<_ClipPlayer> {
  AudioPlayer? _player;
  StreamSubscription<void>? _done;
  bool _playing = false;

  @override
  void dispose() {
    _done?.cancel();
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final p = _player ??= AudioPlayer();
    if (_playing) {
      await p.stop();
      setState(() => _playing = false);
      return;
    }
    final wav = await widget.load(widget.row.id);
    if (wav == null) return;
    _done ??= p.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
    await p.play(BytesSource(wav, mimeType: 'audio/wav'));
    if (mounted) setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: IconButton.filledTonal(
      tooltip: _playing ? S.stop : S.play,
      onPressed: _toggle,
      icon: Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
    ),
    title: Text(widget.label),
    subtitle: Text(S.recordingOn(S.contextLabel(widget.row.contextType), widget.row.recordedAt.toLocal())),
    trailing: Text('${widget.row.durationSec.round()} ث'),
  );
}
