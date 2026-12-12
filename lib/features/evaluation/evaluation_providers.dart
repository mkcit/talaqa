import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/recording_store.dart';
import '../../core/providers.dart';
import '../memory/memory_providers.dart';
import 'evaluation_store.dart';

abstract final class EvaluationAssets {
  static const template = 'assets/prompts/evaluator.txt';
}

final evaluationStoreProvider = FutureProvider<EvaluationStore>((ref) async {
  return DriftEvaluationStore(
    ref.watch(databaseProvider),
    ref.watch(eventLogProvider),
    await ref.watch(learnerIdProvider.future),
    await ref.watch(assessmentConfigProvider.future),
    await ref.watch(cardStoreProvider.future),
  );
});

final evaluatorTemplateProvider = FutureProvider<String>((ref) => ref.read(assetReaderProvider)(EvaluationAssets.template));

/// عدد ما ينتظر التقييم، للشاشة الرئيسية.
final openEvaluationsCountProvider = FutureProvider<int>((ref) async {
  final store = await ref.watch(evaluationStoreProvider.future);
  return (await store.open()).length;
});

/// ما تحتاجه الجلسة لترسل التسجيلات والمحادثات إلى طابور التقييم.
class EvaluationDeps {
  const EvaluationDeps({required this.store, required this.recordings});
  final EvaluationStore store;
  final RecordingStore recordings;
}

final evaluationDepsProvider = FutureProvider<EvaluationDeps>((ref) async => EvaluationDeps(
      store: await ref.watch(evaluationStoreProvider.future),
      recordings: await ref.watch(recordingStoreProvider.future),
    ));
