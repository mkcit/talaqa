import 'package:assessment_engine/assessment_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import '../audio/take_button.dart' show MatchColors;
import 'evaluation_store.dart';

/// تقرير ما بعد التقييم (FR-20): الأبعاد بأسبابها، ونقاط القوة، وأهم الأخطاء
/// مع تصحيحها وشرحها، وعبارة مقترحة.
class EvaluationReport extends StatelessWidget {
  const EvaluationReport({super.key, required this.evaluation, this.initiallyExpanded = false});
  final DoneEvaluation evaluation;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final r = evaluation.result;
    final theme = Theme.of(context);
    final d = evaluation.recordedAt.toLocal();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        title: Text(S.contextLabel(evaluation.request.contextType)),
        subtitle: Text('${d.year}/${d.month}/${d.day}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(S.evalDimensions, style: theme.textTheme.titleSmall),
          for (final dim in evaluatedDimensions)
            if (r.dimensions[dim] case final e?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 2, children: [
                  Row(children: [
                    Expanded(child: Text(dim.labelAr)),
                    Text(e.score.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  LinearProgressIndicator(value: ((e.score - 1) / 4).clamp(0.0, 1.0)),
                  if (e.reasonAr.isNotEmpty) Text(e.reasonAr, style: theme.textTheme.bodySmall),
                ]),
              ),
          if (r.strengths.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(S.evalStrengths, style: theme.textTheme.titleSmall),
            for (final s in r.strengths) Text('✓ $s'),
          ],
          if (r.topErrorList.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(S.evalTopErrors, style: theme.textTheme.titleSmall),
            for (final e in r.topErrorList)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 2, children: [
                  EnText(e.original,
                      style: const TextStyle(color: MatchColors.missing, decoration: TextDecoration.lineThrough)),
                  EnText(e.correction, style: const TextStyle(color: MatchColors.matched, fontWeight: FontWeight.w600)),
                  Text(e.explanationAr, style: theme.textTheme.bodySmall),
                ]),
              ),
          ],
          if (r.suggestedEn case final en?) ...[
            const SizedBox(height: 8),
            Text(S.evalSuggested, style: theme.textTheme.titleSmall),
            EnText(en, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (r.suggestedAr case final ar?) Text(ar),
          ],
        ],
      ),
    );
  }
}
