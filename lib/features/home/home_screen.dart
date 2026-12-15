import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/audio_packs_screen.dart';
import '../streak/streak.dart';
import 'package:session_engine/session_engine.dart';

import '../../core/audio/audio_providers.dart';
import '../evaluation/evaluation_providers.dart';
import '../evaluation/pending_screen.dart';
import '../placement/placement_providers.dart';
import '../placement/placement_screen.dart';
import '../stages/stage_picker.dart';
import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../session/session_providers.dart';
import '../session/session_screen.dart';

/// الشاشة الرئيسية تجيب عن سؤال واحد: ماذا أفعل اليوم؟
/// زر واحد كبير، وكل ما عداه ثانوي.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _maxContentWidth = 640.0;

  @override
  void initState() {
    super.initState();
    // أرقام المراجعة تتغير في قسم المراجعة وفي الجلسات: تُحدَّث كلما ظهرت الرئيسية.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(reviewCountsProvider);
    });
  }

  Future<void> _openPlacement(BuildContext context, WidgetRef ref) async {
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
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => PlacementScreen(
        config: config,
        onComplete: (r) => ref.read(eventLogProvider).append(learnerId: learner, type: PlacementEvents.completed, payload: r),
        onStartAt: (code) async {
          final id = nearestAvailable(code, await ref.read(availableStagesProvider.future));
          if (id != null) await selectStage(ref, id);
          return chosen = id;
        },
        audio: audio,
        evaluation: evaluation,
      ),
    ));
    ref.invalidate(placementResultProvider);
    ref.invalidate(openEvaluationsCountProvider);
    // المرحلة المقترحة اختيرت: يُعرض تنزيل صوتها إن لم يكن منزّلاً.
    if (chosen case final id? when context.mounted) {
      final code = (await ref.read(availableStagesProvider.future)).firstWhere((s) => s.id == id).code;
      if (context.mounted) await offerStagePack(context, ref, id, code);
    }
  }

  Future<void> _open(BuildContext context, WidgetRef ref, HomeState h, SessionMode mode) async {
    final resume = h.resumable;
    // الصوت اختياري: إن تعذّر (منصة بلا ميكروفون مثلاً) تعمل الجلسة نصاً.
    AudioDeps? audio;
    try {
      audio = await ref.read(audioDepsProvider.future);
    } catch (_) {}
    EvaluationDeps? evaluation;
    try {
      evaluation = await ref.read(evaluationDepsProvider.future);
    } catch (_) {}
    late final SessionScreen screen;
    if (mode == SessionMode.full && resume != null) {
      screen = SessionScreen(
        store: h.store,
        unit: resume.unit,
        lesson: resume.lesson,
        plan: planSession(unit: resume.unit, lesson: resume.lesson, mode: resume.session.mode, config: h.config),
        session: resume.session,
        stageCode: h.stageCode,
        config: h.config,
        partnerTemplate: h.partnerTemplate,
        audio: audio,
        evaluation: evaluation,
        memory: h.memory,
      );
    } else {
      final next = h.next;
      if (next == null) return;
      final plan = planSession(unit: next.unit, lesson: next.lesson, mode: mode, config: h.config);
      final session = await h.store.start(plan);
      screen = SessionScreen(
        store: h.store,
        unit: next.unit,
        lesson: next.lesson,
        plan: plan,
        session: session,
        stageCode: h.stageCode,
        config: h.config,
        partnerTemplate: h.partnerTemplate,
        audio: audio,
        evaluation: evaluation,
        memory: h.memory,
      );
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    ref.invalidate(homeStateProvider);
    ref.invalidate(reviewCountsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(homeStateProvider);
    final counts = ref.watch(reviewCountsProvider).value;
    final h = state.value;

    final next = h?.next;
    final resume = h?.resumable;
    final caption = switch (state) {
      AsyncError() => S.failed,
      AsyncData() when resume != null => S.unitLesson(h!.stageCode, resume.unit.order, resume.unit.topicAr,
          resume.unit.lessons.indexOf(resume.lesson) + 1, resume.unit.lessons.length, resume.lesson.titleAr),
      AsyncData() when next != null => S.unitLesson(
          h!.stageCode, next.unit.order, next.unit.topicAr, next.lessonNumber, next.lessonCount, next.lesson.titleAr),
      AsyncData() => S.stageFinished,
      _ => S.loading,
    };
    final String mainLabel;
    if (resume != null) {
      final total = planSession(
              unit: resume.unit, lesson: resume.lesson, mode: resume.session.mode, config: h!.config)
          .steps
          .length;
      mainLabel = '${S.resumeSession} · ${S.stepOf(resume.session.cursor.stepIndex + 1, total)}';
    } else if (next != null) {
      mainLabel = '${S.startToday} · ${S.minutes(next.lesson.totalMinutes)}';
    } else {
      mainLabel = S.startToday;
    }
    final canStart = h != null && (resume != null || next != null);
    final minimumMinutes = h?.config.minimumSteps.fold(0, (a, s) => a + s.minutes);

    return Scaffold(
      appBar: AppBar(title: const Text(S.appName)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(caption, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: FilledButton.icon(
                  onPressed: canStart ? () => _open(context, ref, h, SessionMode.full) : null,
                  icon: Icon(resume != null ? Icons.replay_rounded : Icons.play_arrow_rounded, size: 32),
                  label: Text(mainLabel, style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onPrimary)),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: h != null && next != null ? () => _open(context, ref, h, SessionMode.minimum) : null,
                icon: const Icon(Icons.timer_outlined),
                label: Text(minimumMinutes == null ? S.minimumSession : '${SessionMode.minimum.labelAr} · ${S.minutes(minimumMinutes)}'),
              ),
              const SizedBox(height: 24),
              _InfoCard(
                icon: Icons.school_outlined,
                title: S.levelCardTitle,
                value: switch (ref.watch(placementResultProvider).value) {
                  {'stage': final String s} => S.placementStage(s),
                  _ => S.takePlacement,
                },
                onTap: () => _openPlacement(context, ref),
              ),
              _InfoCard(
                icon: Icons.local_fire_department_outlined,
                title: S.streakTitle,
                value: switch (ref.watch(streakProvider).value) {
                  final st? => S.streakValue(st.current, st.best, st.activeToday),
                  null => S.loading,
                },
              ),
              _InfoCard(
                icon: Icons.style_outlined,
                title: S.dueReviews,
                value: counts == null ? S.loading : S.reviewCounts(counts.due, counts.newToday),
              ),
              _InfoCard(
                icon: Icons.content_paste_outlined,
                title: S.pendingEvaluations,
                value: '${ref.watch(openEvaluationsCountProvider).value ?? 0}',
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PendingEvaluationsScreen()));
                  ref.invalidate(openEvaluationsCountProvider);
                  ref.invalidate(reviewCountsProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.value, this.onTap});

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(value),
          trailing: onTap == null ? null : const Icon(Icons.chevron_left_rounded),
          onTap: onTap,
        ),
      );
}
