import 'package:drift/drift.dart';

import 'database.dart';

/// ملخص نسخة احتياطية يُعرض قبل استعادتها.
typedef BackupSummary = ({DateTime exportedAt, int sessionsDone, int cards, int events});

class BackupException implements Exception {
  const BackupException(this.messageAr);
  final String messageAr;
}

/// نسخ بيانات المتعلم كلها إلى JSON واستعادتها على جهاز آخر.
/// مثل تصدير قاعدة البيانات إلى ملف .bak ثم استعادته: الاستعادة تستبدل بيانات الجهاز كلها.
abstract final class Backup {
  static const format = 'talaqa-backup';
  static const formatVersion = 1;

  /// إعدادات تخص هذا الجهاز فلا تُنسخ ولا تُستبدل: معرّفه، والتذكير، والحساب المفتوح،
  /// ورمز الوالدين وكلمات المرور (فلا تمحوها استعادة نسخة)، وبيانات المزامنة (الرمز السري لا يخرج من الجهاز في ملف نسخة).
  static const localSettings = {
    'deviceId',
    'reminderTime',
    lastBackupKey,
    'activeLearner',
    'parentPin',
    'password',
    'syncRepo',
    'syncToken',
    'syncLastAt',
    'syncPushedSig',
    'syncSeen',
  };
  static const lastBackupKey = 'lastBackupAt';

  /// المفتاح المحلي قد يكون لحساب بعينه (`reminderTime@id`).
  static bool isLocal(String key) => localSettings.contains(key.split('@').first);

  static Future<Map<String, dynamic>> export(AppDatabase db) async {
    List<Map<String, dynamic>> rows<T extends DataClass>(List<T> list) => [for (final r in list) r.toJson()];
    final settings = await db.select(db.appSettings).get();
    final recordingData = await db.select(db.recordingData).get();
    return {
      'format': format,
      'formatVersion': formatVersion,
      'schemaVersion': db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': {
        'appSettings': rows([
          for (final s in settings)
            if (!isLocal(s.key)) s,
        ]),
        'learners': rows(await db.select(db.learners).get()),
        'events': rows(await db.select(db.events).get()),
        'recordings': rows(await db.select(db.recordings).get()),
        // الصوت المسجَّل لا يُنسخ (حجمه كبير)؛ النص والتقييمات تُنسخ.
        'recordingData': rows([for (final r in recordingData) r.copyWith(wav: const Value(null))]),
        'sessionProgress': rows(await db.select(db.sessionProgress).get()),
        'cards': rows(await db.select(db.cards).get()),
        'reviewLogs': rows(await db.select(db.reviewLogs).get()),
        'pendingEvaluations': rows(await db.select(db.pendingEvaluations).get()),
        'metricSamples': rows(await db.select(db.metricSamples).get()),
        'dimensionScores': rows(await db.select(db.dimensionScores).get()),
        'levelSnapshots': rows(await db.select(db.levelSnapshots).get()),
      },
    };
  }

  static Map<String, dynamic> _tables(Map<String, dynamic> json, AppDatabase db) {
    if (json['format'] != format) throw const BackupException('هذا الملف ليس نسخة احتياطية من «طلاقة».');
    if ((json['formatVersion'] as int? ?? 0) > formatVersion ||
        (json['schemaVersion'] as int? ?? 0) > db.schemaVersion) {
      throw const BackupException('هذه النسخة من إصدار أحدث من التطبيق. حدّث التطبيق على هذا الجهاز أولاً.');
    }
    final tables = json['tables'] as Map<String, dynamic>;
    return (json['schemaVersion'] as int? ?? 0) < 5 ? _upgradeTo5(tables) : tables;
  }

  /// نسخة من قبل حسابات الأسرة: نطبّق عليها ترحيل القاعدة نفسه (الإصدار 5) قبل الاستعادة.
  static Map<String, dynamic> _upgradeTo5(Map<String, dynamic> t) {
    List<Map<String, dynamic>> list(String k) => [
      for (final r in (t[k] as List<dynamic>? ?? const [])) Map<String, dynamic>.from(r as Map),
    ];
    final learners = list('learners');
    if (learners.isEmpty) return t;
    final first = learners.first['id'] as String;
    final cards = list('cards');
    final owner = {for (final c in cards) c['id'] as String: c['learnerId'] as String};
    return {
      ...t,
      'learners': [
        for (final l in learners)
          {...l, 'avatar': l['avatar'], 'isParent': l['id'] == first, 'homeDeviceId': null, 'archived': false},
      ],
      'cards': [
        for (final c in cards) {...c, 'id': '${c['learnerId']}:${c['id']}'},
      ],
      'reviewLogs': [
        for (final r in list('reviewLogs')) {...r, 'cardId': '${owner[r['cardId']] ?? first}:${r['cardId']}'},
      ],
      'appSettings': [
        for (final s in list('appSettings'))
          {
            ...s,
            'key': const {'currentStage', 'speechRate.v2'}.contains(s['key']) ? '${s['key']}@$first' : s['key'],
          },
      ],
    };
  }

  static BackupSummary summarize(Map<String, dynamic> json, AppDatabase db) {
    final t = _tables(json, db);
    List<dynamic> list(String k) => t[k] as List<dynamic>? ?? const [];
    return (
      exportedAt: DateTime.parse(json['exportedAt'] as String).toLocal(),
      sessionsDone: list('sessionProgress').where((s) => (s as Map)['status'] == 'completed').length,
      cards: list('cards').length,
      events: list('events').length,
    );
  }

  /// يستبدل بيانات الجهاز بالنسخة في معاملة واحدة: إما تنجح كلها أو لا يتغير شيء.
  static Future<void> restore(AppDatabase db, Map<String, dynamic> json) async {
    final t = _tables(json, db);
    Iterable<Map<String, dynamic>> list(String k) => (t[k] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
    await db.transaction(() async {
      // الأبناء قبل الآباء، حتى لا تعترض المفاتيح الأجنبية.
      for (final table in <TableInfo>[
        db.recordingData,
        db.reviewLogs,
        db.pendingEvaluations,
        db.metricSamples,
        db.dimensionScores,
        db.levelSnapshots,
        db.cards,
        db.sessionProgress,
        db.events,
        db.recordings,
        db.learners,
      ]) {
        await db.delete(table).go();
      }
      final keep = [
        for (final s in await db.select(db.appSettings).get())
          if (isLocal(s.key)) s.key,
      ];
      await (db.delete(db.appSettings)..where((s) => s.key.isNotIn(keep))).go();

      await db.batch((b) {
        b.insertAll(db.appSettings, [
          for (final r in list('appSettings').map(SettingRow.fromJson))
            if (!isLocal(r.key)) r,
        ]);
        b.insertAll(db.learners, list('learners').map(LearnerRow.fromJson));
        b.insertAll(db.events, list('events').map(EventRow.fromJson));
        b.insertAll(db.recordings, list('recordings').map(RecordingRow.fromJson));
        b.insertAll(db.recordingData, list('recordingData').map(RecordingDataRow.fromJson));
        b.insertAll(db.sessionProgress, list('sessionProgress').map(SessionProgressRow.fromJson));
        b.insertAll(db.cards, list('cards').map(CardRow.fromJson));
        b.insertAll(db.reviewLogs, list('reviewLogs').map(ReviewLogRow.fromJson));
        b.insertAll(db.pendingEvaluations, list('pendingEvaluations').map(PendingEvaluationRow.fromJson));
        b.insertAll(db.metricSamples, list('metricSamples').map(MetricSampleRow.fromJson));
        b.insertAll(db.dimensionScores, list('dimensionScores').map(DimensionScoreRow.fromJson));
        b.insertAll(db.levelSnapshots, list('levelSnapshots').map(LevelSnapshotRow.fromJson));
      });
    });
  }

  static Future<void> markExported(AppDatabase db) => db
      .into(db.appSettings)
      .insertOnConflictUpdate(SettingRow(key: lastBackupKey, value: DateTime.now().toUtc().toIso8601String()));

  static Future<DateTime?> lastExport(AppDatabase db) async {
    final row = await (db.select(db.appSettings)..where((s) => s.key.equals(lastBackupKey))).getSingleOrNull();
    return row == null ? null : DateTime.tryParse(row.value)?.toLocal();
  }
}
