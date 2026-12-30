import 'dart:async';

import 'package:curriculum/curriculum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:session_engine/session_engine.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/providers.dart';
import '../audio/audio_packs_screen.dart';
import '../stages/stage_picker.dart';
import '../family/github_sync.dart';
import '../evaluation/evaluation_providers.dart';
import '../../core/ui/strings.dart';
import '../guide/guide.dart';
import '../session/session_providers.dart';
import '../session/session_screen.dart';
import '../session/session_store.dart';

/// شاشة المستوى: تُفتح من دائرته، وتجيب عن سؤال واحد: ما درس اليوم؟
/// زر واحد كبير، وتحته وحدات المستوى ودروسها.
class LevelScreen extends ConsumerStatefulWidget {
  const LevelScreen({super.key});

  @override
  ConsumerState<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends ConsumerState<LevelScreen> {
  static const _maxContentWidth = 640.0;

  @override
  void initState() {
    super.initState();
    // أرقام المراجعة تتغير في قسم المراجعة وفي الجلسات: تُحدَّث كلما ظهرت الرئيسية.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(reviewCountsProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(homeStateProvider);
    final h = state.value;

    final next = h?.next;
    final resume = h?.resumable;
    final caption = switch (state) {
      AsyncError() => S.failed,
      AsyncData() when resume != null => S.unitLesson(
        h!.stageCode,
        resume.unit.order,
        resume.unit.topicAr,
        resume.unit.lessons.indexOf(resume.lesson) + 1,
        resume.unit.lessons.length,
        resume.lesson.titleAr,
      ),
      AsyncData() when next != null => S.unitLesson(
        h!.stageCode,
        next.unit.order,
        next.unit.topicAr,
        next.lessonNumber,
        next.lessonCount,
        next.lesson.titleAr,
      ),
      AsyncData() => S.stageFinished,
      _ => S.loading,
    };
    final String mainLabel;
    if (resume != null) {
      final total = planSession(
        unit: resume.unit,
        lesson: resume.lesson,
        mode: resume.session.mode,
        config: h!.config,
      ).steps.length;
      mainLabel = '${S.resumeSession} · ${S.stepOf(resume.session.cursor.stepIndex + 1, total)}';
    } else if (next != null) {
      mainLabel = '${S.startToday} · ${S.minutes(next.lesson.totalMinutes)}';
    } else {
      mainLabel = S.startToday;
    }
    final canStart = h != null && (resume != null || next != null);
    final minimumMinutes = h?.config.minimumSteps.fold(0, (a, s) => a + s.minutes);

    return Scaffold(
      appBar: AppBar(title: Text(h == null ? '' : S.levelTitle(h.stageCode))),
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
                  onPressed: canStart ? () => openSession(context, ref, h, SessionMode.full) : null,
                  icon: Icon(resume != null ? Icons.replay_rounded : Icons.play_arrow_rounded, size: 32),
                  label: Text(
                    mainLabel,
                    style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: h != null && next != null ? () => openSession(context, ref, h, SessionMode.minimum) : null,
                icon: const Icon(Icons.timer_outlined),
                label: Text(
                  minimumMinutes == null
                      ? S.minimumSession
                      : '${SessionMode.minimum.labelAr} · ${S.minutes(minimumMinutes)}',
                ),
              ),
              // الدرس الذي قبل درسه الحالي بلمسة واحدة؛ وما قبله من القائمة أدناه.
              if (h != null)
                if (h.lessonBefore(resume?.lesson.id ?? next?.lesson.id) case final before?) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: () => openLessonReview(context, ref, h, before.unit, before.lesson),
                    icon: const Icon(Icons.history_edu_rounded),
                    label: Text(S.reviewPrevious(before.lesson.titleAr)),
                  ),
                ],
              const SizedBox(height: 24),
              if (h != null) ...[
                // المستوى المكتوب في نصفين (A2.1 وA2.2): اختيار الجزء يغيّر المرحلة الحالية.
                if (levelParts(ref.watch(availableStagesProvider).value ?? const [], h.stageCode) case final parts
                    when parts.length > 1) ...[
                  SegmentedButton<String>(
                    segments: [
                      for (final (i, p) in parts.indexed) ButtonSegment(value: p.id, label: Text(S.levelPart(i + 1))),
                    ],
                    selected: {parts.firstWhere((p) => p.code == h.stageCode).id},
                    onSelectionChanged: (sel) async {
                      final p = parts.firstWhere((p) => p.id == sel.first);
                      await selectStage(ref, p.id);
                      if (context.mounted) await offerStagePack(context, ref, p.id, p.code);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                Text(S.levelUnits, style: theme.textTheme.titleMedium),
                Text(S.lessonsHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                for (final u in h.content.units)
                  Card(
                    child: ExpansionTile(
                      // الوحدة الحالية مفتوحة، والباقي مطوي.
                      initiallyExpanded: u.id == (resume?.unit.id ?? next?.unit.id),
                      title: Text(S.unitTitle(h.stageCode, u.order, u.topicAr)),
                      subtitle: Text(
                        S.lessonsDone(u.lessons.where((l) => h.completed.contains(l.id)).length, u.lessons.length),
                      ),
                      children: [
                        for (final (i, l) in u.lessons.indexed)
                          _lessonTile(h, u, l, i + 1, (resume?.lesson.id ?? next?.lesson.id) == l.id),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// المنجز يُفتح للمراجعة، والحالي يُكمل، والباقي ينتظر ما قبله.
  Widget _lessonTile(HomeState h, Unit unit, Lesson lesson, int number, bool isCurrent) {
    final done = h.completed.contains(lesson.id);
    return ListTile(
      leading: Icon(
        done
            ? Icons.check_circle_rounded
            : isCurrent
            ? Icons.play_circle_outline_rounded
            : Icons.lock_outline_rounded,
        color: done || isCurrent ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text('$number. ${lesson.titleAr}'),
      subtitle: done || isCurrent ? null : const Text(S.lessonLocked),
      trailing: done || isCurrent ? const Icon(Icons.chevron_right_rounded) : null,
      enabled: done || isCurrent,
      onTap: isCurrent
          ? () => openSession(context, ref, h, SessionMode.full)
          : done
          ? () => openLessonReview(context, ref, h, unit, lesson)
          : null,
    );
  }
}

/// يفتح جلسة اليوم (أو يستأنف الجلسة المفتوحة) للمستوى الحالي.
/// مشتركة بين شاشة المستوى وزر «أكمل» في الرئيسية.
Future<void> openSession(BuildContext context, WidgetRef ref, HomeState h, SessionMode mode) async {
  final resume = mode == SessionMode.full ? h.resumable : null;
  if (resume != null) {
    await _pushSession(context, ref, h, resume.unit, resume.lesson, resume.session.mode, (_) async => resume.session);
  } else if (h.next case final next?) {
    await _pushSession(context, ref, h, next.unit, next.lesson, mode, h.store.start);
  }
}

/// يعود إلى درس منجز: يختار المتعلم تدريباً منه (أو من أوله)، ودرسه الحالي يبقى مكانه.
Future<void> openLessonReview(BuildContext context, WidgetRef ref, HomeState h, Unit unit, Lesson lesson) async {
  final plan = planSession(unit: unit, lesson: lesson, mode: SessionMode.review, config: h.config);
  final step = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _LessonSheet(stageCode: h.stageCode, unit: unit, lesson: lesson, plan: plan),
  );
  if (step == null || !context.mounted) return;
  await _pushSession(
    context,
    ref,
    h,
    unit,
    lesson,
    SessionMode.review,
    (plan) => h.store.startReview(plan, step),
  );
}

Future<void> _pushSession(
  BuildContext context,
  WidgetRef ref,
  HomeState h,
  Unit unit,
  Lesson lesson,
  SessionMode mode,
  Future<ActiveSession> Function(SessionPlan) open,
) async {
  // الصوت اختياري: إن تعذّر (منصة بلا ميكروفون مثلاً) تعمل الجلسة نصاً.
  AudioDeps? audio;
  try {
    audio = await ref.read(audioDepsProvider.future);
  } catch (_) {}
  EvaluationDeps? evaluation;
  try {
    evaluation = await ref.read(evaluationDepsProvider.future);
  } catch (_) {}
  GuidePrefs? guides;
  try {
    guides = await ref.read(guidePrefsProvider.future);
  } catch (_) {}
  final plan = planSession(unit: unit, lesson: lesson, mode: mode, config: h.config);
  final session = await open(plan);
  final before = mode == SessionMode.review ? null : h.lessonBefore(lesson.id);
  final screen = SessionScreen(
    store: h.store,
    unit: unit,
    lesson: lesson,
    plan: plan,
    session: session,
    stageCode: h.stageCode,
    config: h.config,
    partnerTemplate: h.partnerTemplate,
    audio: audio,
    evaluation: evaluation,
    memory: h.memory,
    guides: guides,
    previousLesson: before == null ? null : (c) => openLessonReview(c, ref, h, before.unit, before.lesson),
  );
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  ref.invalidate(homeStateProvider);
  ref.invalidate(reviewCountsProvider);
  // التقدّم يصل إلى لوحة الوالدين بعد الجلسة مباشرة.
  unawaited(autoSync(ref));
}

/// درس منجز وتدريباته: زر واحد للبدء من أوله، أو لمسة على التدريب المطلوب.
class _LessonSheet extends StatelessWidget {
  const _LessonSheet({required this.stageCode, required this.unit, required this.lesson, required this.plan});
  final String stageCode;
  final Unit unit;
  final Lesson lesson;
  final SessionPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(S.unitTitle(stageCode, unit.order, unit.topicAr), style: theme.textTheme.bodyMedium),
        Text('${unit.lessons.indexOf(lesson) + 1}. ${lesson.titleAr}', style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => Navigator.of(context).pop(0),
          icon: const Icon(Icons.replay_rounded),
          label: Text('${S.reviewFromStart} · ${S.minutes(plan.totalMinutes)}', style: const TextStyle(fontSize: 17)),
        ),
        const SizedBox(height: 16),
        Text(S.reviewPickStep, style: theme.textTheme.titleSmall),
        for (final (i, s) in plan.steps.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(radius: 16, child: Text('${i + 1}')),
            title: Text(s.type.labelAr),
            subtitle: Text(guideFor(s, unit).goal),
            onTap: () => Navigator.of(context).pop(i),
          ),
      ],
    );
  }
}
