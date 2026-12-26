import 'package:curriculum/curriculum.dart' show StepType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import 'learner_stats.dart';

/// أعمدة الدقائق لآخر 7 أيام، بأسماء الأيام. اليوم في آخرها.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.minutes, required this.now});
  final List<int> minutes;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = minutes.fold(1, (a, b) => b > a ? b : a);
    final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    return SizedBox(
      height: 92,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, m) in minutes.indexed)
            Expanded(
              child: Semantics(
                label: '${S.weekdaysShort[days[i].weekday - 1]}: ${S.minutes(m)}',
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: 3,
                  children: [
                    if (m > 0) Text('$m', style: theme.textTheme.labelSmall),
                    Container(
                      height: 4 + 52 * m / top,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: i == 6 ? theme.colorScheme.primary : theme.colorScheme.primary.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Text(S.weekdaysShort[days[i].weekday - 1], style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// وقت التدريب والأنشطة المنجزة لحساب واحد.
class TrainingSummary extends ConsumerWidget {
  const TrainingSummary({super.key, required this.learnerId, this.ownView = true});
  final String learnerId;

  /// في شاشة المتعلم نفسه «أنجزتها»، وفي لوحة الوالدين «المنجزة».
  final bool ownView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(learnerStatsProvider(learnerId)).value;
    if (s == null) return const SizedBox.shrink();
    return TrainingSummaryView(stats: s, ownView: ownView);
  }
}

class TrainingSummaryView extends StatelessWidget {
  const TrainingSummaryView({super.key, required this.stats, this.ownView = true});
  final LearnerStats stats;
  final bool ownView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = stats;
    final activities = [
      for (final t in StepType.values)
        if ((s.steps[t] ?? 0) > 0 && t != StepType.reflection) (label: t.labelAr, n: s.steps[t]!),
      if (s.kidsRounds > 0) (label: S.kidsRoundsLabel, n: s.kidsRounds),
      if (s.cardsReviewed > 0) (label: S.cardsReviewedLabel, n: s.cardsReviewed),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(S.trainingTime, style: theme.textTheme.titleMedium),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _Figure(value: S.minutes(s.todayMinutes), label: S.today),
            ),
            Expanded(
              child: _Figure(value: S.minutes(s.weekMinutes), label: S.thisWeek),
            ),
          ],
        ),
        WeekBars(minutes: s.minutesByDay, now: DateTime.now()),
        Text(ownView ? S.activitiesDone : S.activitiesOf, style: theme.textTheme.titleMedium),
        if (activities.isEmpty)
          Text(S.noActivityYet, style: theme.textTheme.bodyMedium)
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final a in activities) Chip(label: Text('${a.label} · ${a.n}'))],
          ),
        if (s.comprehension.total > 0)
          Text(
            '${S.comprehensionLabel}: ${S.comprehensionCorrect(s.comprehension.correct, s.comprehension.total)}',
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          spacing: 2,
          children: [
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// ملخص الحساب المفتوح في شاشة «التقدم».
class MyTrainingSummary extends ConsumerWidget {
  const MyTrainingSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(learnerIdProvider).value;
    if (id == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TrainingSummary(learnerId: id),
    );
  }
}
