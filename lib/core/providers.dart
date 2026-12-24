export 'profiles.dart';

import 'dart:convert';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:curriculum/curriculum.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/database.dart';
import 'db/event_log.dart';
import 'profiles.dart';
import 'platform/platform_services.dart';

/// مسارات الأصول المضمّنة في التطبيق.
abstract final class AssetPaths {
  static const assessmentConfig = 'assets/config/assessment.config.json';
  static const contentRules = 'assets/config/content.rules.json';
  static const stagesIndex = 'assets/content/stages.json';
  static String stageFile(String id) => 'assets/content/$id/stage.json';
  static String contentDir(String id) => 'assets/content/$id/';
}

/// قارئ الأصول؛ يُستبدل في الاختبارات.
final assetReaderProvider = Provider<Future<String> Function(String)>((ref) => rootBundle.loadString);

Future<Map<String, dynamic>> _json(Ref ref, String path) async =>
    jsonDecode(await ref.read(assetReaderProvider)(path)) as Map<String, dynamic>;

final platformServicesProvider = Provider<PlatformServices>((ref) => const DefaultPlatformServices());

final assessmentConfigProvider = FutureProvider<AssessmentConfig>(
  (ref) async => AssessmentConfig.fromJson(await _json(ref, AssetPaths.assessmentConfig)),
);

/// نتيجة تحميل محتوى مرحلة وفحصه.
class ContentStatus {
  const ContentStatus({required this.stage, required this.units, required this.errors, required this.warnings});

  final Stage? stage;
  final List<Unit> units;
  final List<String> errors;
  final List<String> warnings;

  bool get isValid => errors.isEmpty;
}

/// المراحل المتاحة بالترتيب، والمرحلة الافتراضية.
final stagesIndexProvider = FutureProvider<({List<String> ids, String defaultId})>((ref) async {
  final j = await _json(ref, AssetPaths.stagesIndex);
  return (ids: [for (final s in j['stages'] as List) s as String], defaultId: j['default'] as String);
});

/// ملخص كل مرحلة متاحة لشاشة الاختيار.
final availableStagesProvider = FutureProvider<List<({String id, String code, String titleAr, double levelMin})>>((
  ref,
) async {
  final index = await ref.watch(stagesIndexProvider.future);
  return [
    for (final id in index.ids)
      await _json(ref, AssetPaths.stageFile(id)).then(
        (j) => (
          id: id,
          code: j['code'] as String,
          titleAr: j['title_ar'] as String,
          levelMin: (j['levelMin'] as num).toDouble(),
        ),
      ),
  ];
});

abstract final class StageSettings {
  static const key = 'currentStage';
  static const selectedEvent = 'stage_selected';
}

/// المرحلة التي يتعلم منها الحساب المفتوح الآن (من إعداداته، وإلا الافتراضية).
final currentStageIdProvider = FutureProvider<String>((ref) async {
  final index = await ref.watch(stagesIndexProvider.future);
  final db = ref.watch(databaseProvider);
  final key = learnerKey(StageSettings.key, await ref.watch(learnerIdProvider.future));
  final row = await (db.select(db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
  final saved = row?.value;
  return saved != null && index.ids.contains(saved) ? saved : index.defaultId;
});

/// هل اختار المتعلم مستوى بنفسه (من دائرة أو بعد الاختبار)؛ قبل ذلك لا يُعرض «أكمل».
final stageChosenProvider = FutureProvider<bool>((ref) async {
  ref.watch(currentStageIdProvider);
  final db = ref.watch(databaseProvider);
  final key = learnerKey(StageSettings.key, await ref.watch(learnerIdProvider.future));
  return await (db.select(db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull() != null;
});

/// يغيّر المرحلة ويسجّل ذلك؛ كل ما يعتمد على المحتوى يُعاد تحميله.
Future<void> selectStage(WidgetRef ref, String stageId) async {
  final db = ref.read(databaseProvider);
  final learner = await ref.read(learnerIdProvider.future);
  await db
      .into(db.appSettings)
      .insertOnConflictUpdate(AppSettingsCompanion.insert(key: learnerKey(StageSettings.key, learner), value: stageId));
  final log = ref.read(eventLogProvider);
  await log.append(learnerId: learner, type: StageSettings.selectedEvent, payload: {'stageId': stageId});
  ref.invalidate(currentStageIdProvider);
}

/// يحمّل المرحلة الحالية ووحداتها المكتوبة ويفحصها قبل تحويلها إلى نماذج.
final contentStatusProvider = FutureProvider<ContentStatus>((ref) async {
  final rules = ContentRules.fromJson(await _json(ref, AssetPaths.contentRules));
  final stageId = await ref.watch(currentStageIdProvider.future);
  final stageJson = await _json(ref, AssetPaths.stageFile(stageId));
  final stageReport = validateStage(stageJson, rules);
  final errors = [...stageReport.errors];
  final warnings = [...stageReport.warnings];
  if (!stageReport.isValid) {
    return ContentStatus(stage: null, units: const [], errors: errors, warnings: warnings);
  }
  final stage = Stage.fromJson(stageJson);
  final units = <Unit>[];
  for (final unitRef in stage.units.where((u) => u.isWritten)) {
    final unitJson = await _json(ref, '${AssetPaths.contentDir(stageId)}${unitRef.file}');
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
