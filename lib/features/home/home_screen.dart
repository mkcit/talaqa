import 'dart:async';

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
import '../session/session_providers.dart';
import '../session/session_screen.dart';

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
                          ListTile(
                            dense: true,
                            leading: Icon(
                              h.completed.contains(l.id)
                                  ? Icons.check_circle_rounded
                                  : l.id == (resume?.lesson.id ?? next?.lesson.id)
                                  ? Icons.play_circle_outline_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: h.completed.contains(l.id) ? theme.colorScheme.primary : null,
                            ),
                            title: Text('${i + 1}. ${l.titleAr}'),
                          ),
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
}

/// يفتح جلسة اليوم (أو يستأنف الجلسة المفتوحة) للمستوى الحالي.
/// مشتركة بين شاشة المستوى وزر «أكمل» في الرئيسية.
Future<void> openSession(BuildContext context, WidgetRef ref, HomeState h, SessionMode mode) async {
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
  // التقدّم يصل إلى لوحة الوالدين بعد الجلسة مباشرة.
  unawaited(autoSync(ref));
}
