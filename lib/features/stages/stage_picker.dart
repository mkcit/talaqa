import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../audio/audio_packs_screen.dart';

/// مراتب المراحل للمقارنة، من الأسهل إلى الأصعب.
const stageOrder = ['Pre-A1', 'A1', 'A2.1', 'A2.2', 'B1.1', 'B1.2', 'B2.1', 'B2.2', 'C1.1', 'C1.2'];

/// أقرب مرحلة متاحة لا تتجاوز المرحلة المقترحة (أو أسهل المتاح إن لم توجد).
/// مراحل المستوى نفسه بالترتيب: A2 ← A2.1 ثم A2.2. Pre-A1 وA1 مرحلة واحدة.
List<({String id, String code, String titleAr, double levelMin})> levelParts(
  List<({String id, String code, String titleAr, double levelMin})> stages,
  String code,
) {
  final level = code.split('.').first;
  return stages.where((s) => s.code == level || s.code.startsWith('$level.')).toList()
    ..sort((a, b) => stageOrder.indexOf(a.code).compareTo(stageOrder.indexOf(b.code)));
}

String? nearestAvailable(
  String suggestedCode,
  List<({String id, String code, String titleAr, double levelMin})> available,
) {
  if (available.isEmpty) return null;
  final target = stageOrder.indexOf(suggestedCode);
  ({String id, String code, String titleAr, double levelMin})? best;
  for (final s in available) {
    final i = stageOrder.indexOf(s.code);
    if (i <= target && (best == null || i > stageOrder.indexOf(best.code))) best = s;
  }
  return (best ?? available.first).id;
}

class StagePickerScreen extends ConsumerWidget {
  const StagePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stages = ref.watch(availableStagesProvider).value ?? const [];
    final current = ref.watch(currentStageIdProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.stageTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(S.stagePickerHint),
              const SizedBox(height: 4),
              Text(S.stageUnitsNote, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: current,
                onChanged: (id) async {
                  if (id == null || id == current) return;
                  final messenger = ScaffoldMessenger.of(context);
                  final code = stages.firstWhere((s) => s.id == id).code;
                  await selectStage(ref, id);
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(S.stageChanged(code))));
                  if (context.mounted) await offerStagePack(context, ref, id, code);
                },
                child: Column(
                  children: [
                    for (final s in stages)
                      Card(
                        child: RadioListTile<String>(
                          value: s.id,
                          title: Text(
                            S.level(s.code),
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.start,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(s.titleAr),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
