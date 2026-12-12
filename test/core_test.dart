import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:talaqa/core/db/database.dart';
import 'package:talaqa/core/db/event_log.dart';
import 'package:talaqa/core/platform/platform_services.dart';
import 'package:talaqa/core/providers.dart';
import 'package:talaqa/features/system_check/worked_example.dart';

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [
    // يقرأ الأصول من القرص بدل حزمة الأصول، فيختبر الملفات نفسها.
    assetReaderProvider.overrideWithValue((path) => File(path).readAsString()),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('المحتوى يُحمَّل ويُفحص: وحدة واحدة صالحة و7 وحدات لم تُكتب', () async {
    final status = await _container().read(contentStatusProvider.future);
    expect(status.isValid, isTrue, reason: status.errors.join('\n'));
    expect(status.stage!.code, 'A2.1');
    expect(status.units.single.chunks.length, 30);
    expect(status.warnings.length, 7);
  });

  test('محتوى فيه خطأ يُرفض ولا تُحمَّل وحدته', () async {
    final c = ProviderContainer(overrides: [
      assetReaderProvider.overrideWithValue((path) async {
        final text = await File(path).readAsString();
        if (!path.endsWith('unit_01.json')) return text;
        final j = jsonDecode(text) as Map<String, dynamic>;
        (j['chunks'] as List).removeRange(0, 10);
        return jsonEncode(j);
      }),
    ]);
    addTearDown(c.dispose);
    final status = await c.read(contentStatusProvider.future);
    expect(status.isValid, isFalse);
    expect(status.units, isEmpty);
    expect(status.errors.first, startsWith('unit_01.json:'));
  });

  test('مرحلة غير صالحة لا تُحمَّل وحداتها', () async {
    final c = ProviderContainer(overrides: [
      assetReaderProvider.overrideWithValue((path) async {
        final text = await File(path).readAsString();
        if (!path.endsWith('stage.json')) return text;
        return jsonEncode({...jsonDecode(text) as Map<String, dynamic>, 'code': 'Z9'});
      }),
    ]);
    addTearDown(c.dispose);
    final status = await c.read(contentStatusProvider.future);
    expect(status.stage, isNull);
    expect(status.isValid, isFalse);
  });

  test('المثال المحسوب داخل التطبيق يطابق الوثيقة', () async {
    final cfg = await _container().read(assessmentConfigProvider.future);
    final lines = runWorkedExample(cfg);
    expect(lines.length, 7);
    for (final l in lines) {
      expect(l.matches, isTrue, reason: '${l.labelAr}: ${l.computed} ≠ ${l.expected}');
    }
    expect(cfg, isA<AssessmentConfig>());
  });

  group('قاعدة البيانات', () {
    late AppDatabase db;
    late EventLog log;
    setUp(() {
      // قاعدة في الذاكرة بالإعدادات الأصلية نفسها.
      db = AppDatabase(NativeDatabase.memory(setup: configureNativeSqlite));
      log = EventLog(db);
    });
    tearDown(() => db.close());

    test('متعلم واحد ومعرّف جهاز ثابت', () async {
      final a = await log.ensureLearner();
      final b = await log.ensureLearner();
      expect(a, b);
      expect(await log.deviceId(), await log.deviceId());
    });

    test('إضافة الأحداث وعدّها', () async {
      final learner = await log.ensureLearner();
      await log.append(learnerId: learner, type: 'system_check', payload: {'x': 1});
      await log.append(learnerId: learner, type: 'system_check');
      expect(await log.count(), 2);
      final row = await db.select(db.events).get();
      expect(jsonDecode(row.first.payload), {'x': 1});
    });

    test('سجل الأحداث يُضاف إليه فقط: لا تعديل ولا حذف', () async {
      final learner = await log.ensureLearner();
      final id = await log.append(learnerId: learner, type: 'a');
      await expectLater(
        db.customStatement("UPDATE events SET payload = '{}' WHERE id = '$id'"),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement("DELETE FROM events WHERE id = '$id'"),
        throwsA(anything),
      );
      expect(await log.count(), 1);
    });

    test('حقل المزامنة وحده يُحدَّث', () async {
      final learner = await log.ensureLearner();
      final id = await log.append(learnerId: learner, type: 'a');
      await (db.update(db.events)..where((e) => e.id.equals(id)))
          .write(EventsCompanion(syncedAt: Value(DateTime.utc(2026, 12, 11))));
      final row = await (db.select(db.events)..where((e) => e.id.equals(id))).getSingle();
      expect(row.syncedAt, isNotNull);
    });

    test('حدث لمتعلم غير موجود يُرفض (المفاتيح الأجنبية مفعّلة)', () async {
      await expectLater(log.append(learnerId: 'ghost', type: 'a'), throwsA(anything));
    });
  });

  group('اسم النظام', () {
    test('الأنظمة الأصلية والمتصفح', () {
      const android = DefaultPlatformServices(web: false, platform: TargetPlatform.android);
      expect(android.platformLabelAr, 'أندرويد');
      expect(android.isDesktop, isFalse);
      const windows = DefaultPlatformServices(web: false, platform: TargetPlatform.windows);
      expect(windows.isDesktop, isTrue);
      const iphoneWeb = DefaultPlatformServices(web: true, platform: TargetPlatform.iOS);
      expect(iphoneWeb.platformLabelAr, 'متصفح على iOS');
      expect(iphoneWeb.isWeb, isTrue);
      expect(iphoneWeb.isDesktop, isFalse);
      for (final t in TargetPlatform.values) {
        expect(DefaultPlatformServices(web: false, platform: t).platformLabelAr, isNotEmpty);
      }
    });
  });
}
