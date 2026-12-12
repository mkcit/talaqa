import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_engine/memory_engine.dart';

import '../../core/providers.dart';
import 'card_store.dart';

abstract final class MemoryAssets {
  static const config = 'assets/config/memory.config.json';
}

final memoryConfigProvider = FutureProvider<MemoryConfig>((ref) async {
  final text = await ref.read(assetReaderProvider)(MemoryAssets.config);
  return MemoryConfig.fromJson(jsonDecode(text) as Map<String, dynamic>);
});

final cardStoreProvider = FutureProvider<CardStore>((ref) async {
  final learner = await ref.watch(learnerIdProvider.future);
  return DriftCardStore(ref.watch(databaseProvider), ref.watch(eventLogProvider), learner);
});

/// ما يحتاجه المراجِع: المخزن والجدولة والإعدادات.
class MemoryDeps {
  const MemoryDeps({required this.store, required this.config, required this.scheduler});
  final CardStore store;
  final MemoryConfig config;
  final MemoryScheduler scheduler;
}

final memoryDepsProvider = FutureProvider<MemoryDeps>((ref) async {
  final config = await ref.watch(memoryConfigProvider.future);
  return MemoryDeps(
    store: await ref.watch(cardStoreProvider.future),
    config: config,
    scheduler: MemoryScheduler(config),
  );
});

/// أرقام الشاشة الرئيسية: المستحق الآن، والجديد المتاح اليوم.
class ReviewCounts {
  const ReviewCounts({required this.due, required this.newToday});
  final int due;
  final int newToday;
}

ReviewCounts countReviews(List<StudyCard> cards, List<ReviewRecord> logs, MemoryConfig config, String stageCode, DateTime now) {
  final remainingNew = config.newCardsPerDayFor(stageCode) - newIntroducedOn(logs, day: now);
  final allowed = remainingNew < 0 ? 0 : remainingNew;
  final fresh = newCount(cards);
  return ReviewCounts(due: dueCount(cards, now: now), newToday: fresh < allowed ? fresh : allowed);
}
