import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:session_engine/session_engine.dart' show SessionMode;
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../audio/audio_packs_screen.dart';
import '../evaluation/evaluation_providers.dart';
import '../evaluation/pending_screen.dart';
import '../placement/placement_providers.dart';
import '../placement/placement_screen.dart';
import '../session/session_providers.dart';
import '../stages/stage_picker.dart';
import '../streak/streak.dart';
import 'home_screen.dart';
import '../family/profile_screens.dart';

/// المستويات كما يعرفها المتعلم. A2 وB1 وB2 تجمع نصفيها (A2.1 ثم A2.2) في دائرة واحدة؛
/// والمستوى بلا مرحلة مكتوبة يظهر «قريباً».
const _levels = [
  (label: 'Pre A1', code: 'Pre-A1', nameAr: 'البداية'),
  (label: 'A1', code: 'A1', nameAr: 'مبتدئ'),
  (label: 'A2', code: 'A2', nameAr: 'أساسي'),
  (label: 'B1', code: 'B1', nameAr: 'متوسط'),
  (label: 'B2', code: 'B2', nameAr: 'فوق المتوسط'),
  (label: 'C1', code: 'C1', nameAr: 'متقدم'),
  (label: 'C2', code: 'C2', nameAr: 'متمكّن'),
];

/// تقدّم كل مرحلة: الدروس المكتملة من مجموع دروس وحداتها المكتوبة.
final levelProgressProvider = FutureProvider<Map<String, ({int done, int total})>>((ref) async {
  ref.watch(homeStateProvider); // يُعاد الحساب بعد كل جلسة.
  final stages = await ref.watch(availableStagesProvider.future);
  final completed = await (await ref.watch(sessionStoreProvider.future)).completedLessonIds();
  final read = ref.read(assetReaderProvider);
  return {
    for (final s in stages)
      s.id: (
        done: completed.where((l) => l.startsWith('${s.id}.')).length,
        // كل وحدة ست دروس (المولّد والوحدة الأولى اليدوية).
        total:
            ((jsonDecode(await read(AssetPaths.stageFile(s.id))) as Map)['units'] as List)
                .where((u) => (u as Map)['file'] != null)
                .length *
            6,
      ),
  };
});

/// الشاشة الأولى: دائرة «اختبر مستواك»، ثم دائرة لكل مستوى.
class LevelsScreen extends ConsumerStatefulWidget {
  const LevelsScreen({super.key});

  @override
  ConsumerState<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends ConsumerState<LevelsScreen> {
  /// المرحلة التي تفتحها دائرة المستوى: الحالية إن كانت منه، ثم المقترحة، ثم أول نصف لم يكتمل.
  String _stageToOpen(
    List<String> ids,
    String? current,
    String? suggested,
    Map<String, ({int done, int total})> progress,
  ) {
    if (ids.contains(current)) return current!;
    if (ids.contains(suggested)) return suggested!;
    return ids.firstWhere(
      (id) => switch (progress[id]) {
        (done: final d, total: final t) => d < t,
        _ => true,
      },
      orElse: () => ids.last,
    );
  }

  Future<void> _openLevel(String id, String code) async {
    if (ref.read(currentStageIdProvider).value != id) await selectStage(ref, id);
    if (!mounted) return;
    await offerStagePack(context, ref, id, code);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LevelScreen()));
    ref.invalidate(levelProgressProvider);
    ref.invalidate(reviewCountsProvider);
  }

  Future<void> _openPlacement() async {
    final navigator = Navigator.of(context);
    final config = await ref.read(placementConfigProvider.future);
    final learner = await ref.read(learnerIdProvider.future);
    AudioDeps? audio;
    EvaluationDeps? evaluation;
    try {
      audio = await ref.read(audioDepsProvider.future);
    } catch (_) {}
    try {
      evaluation = await ref.read(evaluationDepsProvider.future);
    } catch (_) {}
    String? chosen;
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PlacementScreen(
          config: config,
          onComplete: (r) =>
              ref.read(eventLogProvider).append(learnerId: learner, type: PlacementEvents.completed, payload: r),
          onStartAt: (code) async => chosen = nearestAvailable(code, await ref.read(availableStagesProvider.future)),
          audio: audio,
          evaluation: evaluation,
        ),
      ),
    );
    ref.invalidate(placementResultProvider);
    ref.invalidate(openEvaluationsCountProvider);
    // «ابدأ من المرحلة» في النتيجة: يفتح المستوى المقترح مباشرة.
    if (chosen case final id?) {
      final code = (await ref.read(availableStagesProvider.future)).firstWhere((s) => s.id == id).code;
      await _openLevel(id, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stages = ref.watch(availableStagesProvider).value ?? const [];
    final progress = ref.watch(levelProgressProvider).value ?? const {};
    final current = ref.watch(currentStageIdProvider).value;
    final placed = switch (ref.watch(placementResultProvider).value) {
      {'stage': final String s} => s,
      _ => null,
    };
    final suggested = placed == null ? null : nearestAvailable(placed, stages);
    final streak = ref.watch(streakProvider).value;
    final pending = ref.watch(openEvaluationsCountProvider).value ?? 0;
    final h = ref.watch(homeStateProvider).value;
    final chosen = ref.watch(stageChosenProvider).value ?? false;
    // «أكمل» بعد أن يختار المتعلم مستوى، أو إن كانت عنده جلسة مفتوحة.
    final continueLabel = switch (h) {
      HomeState(resumable: final r?) => S.continueLesson(
        h.stageCode,
        r.unit.order,
        r.unit.lessons.indexOf(r.lesson) + 1,
        r.lesson.titleAr,
      ),
      HomeState(next: final n?) when chosen => S.todayLesson(
        h.stageCode,
        n.unit.order,
        n.lessonNumber,
        n.lesson.titleAr,
        n.lesson.totalMinutes,
      ),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: const Text(S.appName), actions: const [ProfileButton()]),
      body: Center(
        child: ConstrainedBox(
          // على اللابتوب تتسع الدوائر لصف واحد بدل عمود ضيق.
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (streak != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Icon(Icons.local_fire_department_rounded, color: theme.colorScheme.tertiary),
                    Flexible(child: Text(S.streakValue(streak.current, streak.best, streak.activeToday))),
                  ],
                ),
              if (continueLabel != null && h != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(72),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () async {
                        await openSession(context, ref, h, SessionMode.full);
                        ref.invalidate(levelProgressProvider);
                      },
                      child: Row(
                        spacing: 12,
                        children: [
                          const Icon(Icons.play_circle_fill_rounded, size: 36),
                          Expanded(
                            child: Text(
                              continueLabel,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Center(
                child: _Circle(
                  size: 150,
                  filled: true,
                  onTap: _openPlacement,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Icon(Icons.quiz_rounded, size: 40, color: theme.colorScheme.onPrimary),
                      Text(
                        S.testYourLevel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                placed == null ? S.testYourLevelHint : S.yourLevelIs(placed),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 18,
                runSpacing: 22,
                children: [
                  for (final lv in _levels)
                    if ([for (final p in levelParts(stages, lv.code)) p.id] case final ids when ids.isNotEmpty)
                      _LevelCircle(
                        label: lv.label,
                        nameAr: lv.nameAr,
                        // تقدّم المستوى كله: دروس نصفيه معاً.
                        progress: switch (ids.fold((
                          d: 0,
                          t: 0,
                        ), (a, id) => (d: a.d + (progress[id]?.done ?? 0), t: a.t + (progress[id]?.total ?? 0)))) {
                          (d: final d, t: final t) when t > 0 => d / t,
                          _ => 0,
                        },
                        note: (chosen && ids.contains(current))
                            ? S.levelCurrent
                            : ids.contains(suggested)
                            ? S.levelSuggested
                            : null,
                        highlighted: (chosen && ids.contains(current)),
                        onTap: () {
                          final id = _stageToOpen(ids, current, suggested, progress);
                          _openLevel(id, stages.firstWhere((s) => s.id == id).code);
                        },
                      )
                    else
                      _LevelCircle(label: lv.label, nameAr: lv.nameAr, progress: null, note: S.comingSoon),
                ],
              ),
              if (pending > 0) ...[
                const SizedBox(height: 28),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.content_paste_outlined),
                    title: const Text(S.pendingEvaluations),
                    subtitle: Text('$pending'),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () async {
                      await Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const PendingEvaluationsScreen()));
                      ref.invalidate(openEvaluationsCountProvider);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.child, this.onTap, this.filled = false, this.highlighted = false});
  final double size;
  final Widget child;
  final VoidCallback? onTap;
  final bool filled;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      shape: const CircleBorder(),
      color: filled
          ? c.primary
          : onTap == null
          ? c.surfaceContainerHighest
          : highlighted
          ? c.primaryContainer
          : c.surfaceContainerLow,
      elevation: filled ? 3 : 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// دائرة مستوى: حلقة التقدّم حولها، والرمز في وسطها، والاسم العربي تحتها.
class _LevelCircle extends StatelessWidget {
  const _LevelCircle({
    required this.label,
    required this.nameAr,
    required this.progress,
    this.note,
    this.highlighted = false,
    this.onTap,
  });
  final String label;
  final String nameAr;
  final double? progress;
  final String? note;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    return SizedBox(
      width: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              _Circle(
                size: 92,
                highlighted: highlighted,
                onTap: onTap,
                child: Text(
                  label,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: enabled ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (progress != null)
                IgnorePointer(
                  child: SizedBox.square(
                    dimension: 100,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      color: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
            ],
          ),
          Text(nameAr, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          if (note != null)
            Text(
              note!,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: enabled ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}
