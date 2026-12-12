import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:talaqa/core/db/database.dart';
import 'package:talaqa/core/db/event_log.dart';
import 'package:talaqa/features/memory/card_store.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final config = MemoryConfig.fromJson(_read('assets/config/memory.config.json'));
final now = DateTime.utc(2026, 12, 12, 9);

void main() {
  late AppDatabase db;
  late EventLog log;
  late DriftCardStore store;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(setup: configureNativeSqlite));
    log = EventLog(db);
    store = DriftCardStore(db, log, await log.ensureLearner());
  });
  tearDown(() => db.close());

  List<StudyCard> noticed(String n, [String? sentence]) =>
      cardsForNoticedChunk(unit.chunk('a2_1.u01.c$n')!, unitId: unit.id, personalSentence: sentence, now: now);

  test('إضافة البطاقات وقراءتها كما هي', () async {
    expect(await store.addCards(noticed('05', 'I live in Gaza.')), 2);
    final cards = await store.allCards();
    expect(cards.map((c) => c.id), containsAll(['a2_1.u01.c05#produce', 'a2_1.u01.c05#cloze']));
    expect(cards.firstWhere((c) => c.type == CardType.cloze).promptEn, '_____ Gaza.');
    expect(await log.count(), 2, reason: 'حدث لكل بطاقة');
  });

  test('إضافة البطاقة نفسها مرتين لا تكررها ولا تمسح تقدمها', () async {
    await store.addCards(noticed('05'));
    final card = (await store.allCards()).first;
    final r = MemoryScheduler(config, fuzz: false).review(card, Rating.good, at: now);
    await store.saveReview(r.card, r.log);
    expect(await store.addCards(noticed('05', 'I live in Gaza.')), 0);
    final again = (await store.allCards()).firstWhere((c) => c.id == card.id);
    expect(again.isNew, isFalse);
  });

  test('حفظ المراجعة يحدّث البطاقة ويضيف سجلاً وحدثاً', () async {
    await store.addCards([cardForTappedChunk(unit.chunk('a2_1.u01.c06')!, unitId: unit.id, now: now)]);
    final card = (await store.allCards()).single;
    final r = MemoryScheduler(config, fuzz: false).review(card, Rating.hard, at: now, durationMs: 3200);
    await store.saveReview(r.card, r.log);

    final saved = (await store.allCards()).single;
    expect(saved.isNew, isFalse);
    expect(saved.due, r.card.due);
    final logs = await store.reviewLogs();
    expect(logs.single.rating, Rating.hard);
    expect(logs.single.durationMs, 3200);
    expect(logs.single.wasNew, isTrue);
    final types = [for (final e in await db.select(db.events).get()) e.type];
    expect(types, [CardEvents.created, CardEvents.reviewed]);
    // الموعد في عموده المستقل يطابق ما في البطاقة
    final row = await db.select(db.cards).getSingle();
    // قاعدة البيانات تحفظ الوقت بالثواني وتعيده بتوقيت الجهاز: اللحظة نفسها.
    expect(row.due.difference(r.card.due).inSeconds.abs(), lessThan(1));
    expect(row.isNew, isFalse);
  });

  test('قاعدة من الدفعة 1 (الإصدار 2) تُرقّى إلى 3 دون فقد بياناتها', () async {
    final dir = await Directory.systemTemp.createTemp('talaqa-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/talaqa.sqlite');

    // ننشئ قاعدة حالية ثم نعيدها كما كانت في الإصدار 2: بلا جدولي البطاقات.
    final old = AppDatabase(NativeDatabase(file, setup: configureNativeSqlite));
    final oldLog = EventLog(old);
    final learner = await oldLog.ensureLearner();
    await oldLog.append(learnerId: learner, type: 'session_started');
    await old.customStatement('DROP TABLE recording_data');
    await old.customStatement('DROP TABLE review_logs');
    await old.customStatement('DROP TABLE cards');
    await old.customStatement('PRAGMA user_version = 2');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file, setup: configureNativeSqlite));
    addTearDown(upgraded.close);
    final upLog = EventLog(upgraded);
    expect(await upLog.count(), 1, reason: 'الأحداث القديمة باقية');
    final up = DriftCardStore(upgraded, upLog, await upLog.ensureLearner());
    expect(await up.addCards(noticed('03')), 2);
    expect((await up.allCards()).length, 2);
  });
}
