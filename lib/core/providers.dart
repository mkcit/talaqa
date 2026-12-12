import 'dart:convert';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:curriculum/curriculum.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/database.dart';
import 'db/event_log.dart';
import 'platform/platform_services.dart';

/// مسارات الأصول المضمّنة في التطبيق.
abstract final class AssetPaths {
  static const assessmentConfig = 'assets/config/assessment.config.json';
  static const contentRules = 'assets/config/content.rules.json';
  static const stageA21 = 'assets/content/a2_1/stage.json';
  static const contentDirA21 = 'assets/content/a2_1/';
}

/// قارئ الأصول؛ يُستبدل في الاختبارات.
final assetReaderProvider = Provider<Future<String> Function(String)>(
  (ref) => rootBundle.loadString,
);

Future<Map<String, dynamic>> _json(Ref ref, String path) async =>
    jsonDecode(await ref.read(assetReaderProvider)(path)) as Map<String, dynamic>;

final platformServicesProvider = Provider<PlatformServices>(
  (ref) => const DefaultPlatformServices(),
);

final assessmentConfigProvider = FutureProvider<AssessmentConfig>(
  (ref) async => AssessmentConfig.fromJson(await _json(ref, AssetPaths.assessmentConfig)),
);

/// نتيجة تحميل محتوى مرحلة وفحصه.
class ContentStatus {
  const ContentStatus({
    required this.stage,
    required this.units,
    required this.errors,
    required this.warnings,
  });

  final Stage? stage;
  final List<Unit> units;
  final List<String> errors;
  final List<String> warnings;

  bool get isValid => errors.isEmpty;
}

/// يحمّل مرحلة A2.1 ووحداتها المكتوبة ويفحصها قبل تحويلها إلى نماذج.
final contentStatusProvider = FutureProvider<ContentStatus>((ref) async {
  final rules = ContentRules.fromJson(await _json(ref, AssetPaths.contentRules));
  final stageJson = await _json(ref, AssetPaths.stageA21);
  final stageReport = validateStage(stageJson, rules);
  final errors = [...stageReport.errors];
  final warnings = [...stageReport.warnings];
  if (!stageReport.isValid) {
    return ContentStatus(stage: null, units: const [], errors: errors, warnings: warnings);
  }
  final stage = Stage.fromJson(stageJson);
  final units = <Unit>[];
  for (final unitRef in stage.units.where((u) => u.isWritten)) {
    final unitJson = await _json(ref, '${AssetPaths.contentDirA21}${unitRef.file}');
    final report = validateUnit(unitJson, rules);
    errors.addAll(report.errors.map((e) => '${unitRef.file}: $e'));
    warnings.addAll(report.warnings.map((w) => '${unitRef.file}: $w'));
    if (report.isValid) units.add(Unit.fromJson(unitJson));
  }
  return ContentStatus(stage: stage, units: units, errors: errors, warnings: warnings);
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final eventLogProvider = Provider<EventLog>((ref) => EventLog(ref.watch(databaseProvider)));

/// معرّف المتعلم الوحيد، ويُنشأ عند أول تشغيل.
final learnerIdProvider = FutureProvider<String>(
  (ref) => ref.watch(eventLogProvider).ensureLearner(),
);
