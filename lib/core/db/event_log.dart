import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

/// اسم الحساب الأول قبل أن يسمّيه صاحبه.
const singleLearnerName = 'أنا';

/// المدخل الوحيد للكتابة في سجل الأحداث.
class EventLog {
  EventLog(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  /// معرّف هذا الجهاز؛ يُولَّد مرة واحدة ويُحفظ.
  Future<String> deviceId() async {
    const key = 'deviceId';
    final row = await (_db.select(_db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
    if (row != null) return row.value;
    final id = _uuid.v4();
    await _db.into(_db.appSettings).insert(AppSettingsCompanion.insert(key: key, value: id));
    return id;
  }

  /// أول حساب على الجهاز، ويُنشئه إن لم يوجد حساب لهذا الجهاز. صاحبه يسمّيه ويحدد إن كان لأحد الوالدين.
  Future<String> ensureLearner() async {
    final device = await deviceId();
    final existing =
        await (_db.select(_db.learners)
              ..where((l) => (l.homeDeviceId.isNull() | l.homeDeviceId.equals(device)) & l.archived.equals(false))
              ..orderBy([(l) => OrderingTerm.asc(l.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final id = _uuid.v4();
    await _db
        .into(_db.learners)
        .insert(
          LearnersCompanion.insert(
            id: id,
            name: singleLearnerName,
            createdAt: DateTime.now().toUtc(),
            avatar: const Value('lion'),
            homeDeviceId: Value(device),
          ),
        );
    return id;
  }

  /// يضيف حدثاً ويعيد معرّفه. الحفظ فوري في معاملة واحدة.
  Future<String> append({
    required String learnerId,
    required String type,
    Map<String, Object?> payload = const {},
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.events)
        .insert(
          EventsCompanion.insert(
            id: id,
            learnerId: learnerId,
            type: type,
            payload: jsonEncode(payload),
            createdAt: DateTime.now().toUtc(),
            deviceId: await deviceId(),
          ),
        );
    return id;
  }

  Future<int> count() async {
    final c = _db.events.id.count();
    final row = await (_db.selectOnly(_db.events)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }
}
