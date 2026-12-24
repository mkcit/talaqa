import 'dart:convert';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

abstract final class PlacementEvents {
  static const completed = 'placement_completed';
}

final placementConfigProvider = FutureProvider<PlacementConfig>((ref) async {
  final text = await ref.read(assetReaderProvider)('assets/config/placement.json');
  return PlacementConfig.fromJson(jsonDecode(text) as Map<String, dynamic>);
});

/// آخر نتيجة لاختبار المستوى (من سجل الأحداث)، أو null إن لم يُجرَ.
final placementResultProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final db = ref.watch(databaseProvider);
  final learner = await ref.watch(learnerIdProvider.future);
  final row =
      await (db.select(db.events)
            ..where((e) => e.type.equals(PlacementEvents.completed) & e.learnerId.equals(learner))
            ..orderBy([(e) => OrderingTerm.desc(e.createdAt)])
            ..limit(1))
          .getSingleOrNull();
  return row == null ? null : jsonDecode(row.payload) as Map<String, dynamic>;
});
