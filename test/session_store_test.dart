import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:session_engine/session_engine.dart';
import 'package:talaqa/core/db/database.dart';
import 'package:talaqa/core/db/event_log.dart';
import 'package:talaqa/features/session/session_store.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final unit = Unit.fromJson(_read('assets/content/a2_1/unit_01.json'));
final config = SessionConfig.fromJson(_read('assets/config/session.config.json'));
SessionPlan plan(int lesson, [SessionMode mode = SessionMode.full]) =>
    planSession(unit: unit, lesson: unit.lessons[lesson], mode: mode, config: config);

Future<(AppDatabase, DriftSessionStore, EventLog)> _open(QueryExecutor executor) async {
  final db = AppDatabase(executor);
  final log = EventLog(db);
  final learner = await log.ensureLearner();
  return (db, DriftSessionStore(db, log, learner), log);
}

void main() {
  late AppDatabase db;
  late DriftSessionStore store;
  late EventLog log;
  setUp(() async {
    (db, store, log) = await _open(NativeDatabase.memory(setup: configureNativeSqlite));
  });
  tearDown(() => db.close());

  test('لا جلسة جارية في البداية', () async {
    expect(await store.loadActive(), isNull);
    expect(await store.completedLessonIds(), isEmpty);
  });

  test('بدء جلسة يحفظها ويسجل حدثاً', () async {
    final s = await store.start(plan(0));
    final active = await store.loadActive();
    expect(active!.sessionId, s.sessionId);
    expect(active.lessonId, 'a2_1.u01.l1');
    expect(active.mode, SessionMode.full);
    expect(active.cursor.stepIndex, 0);
    expect(await log.count(), 1);
  });

  test('الموضع المحفوظ كل بضع ثوانٍ يعود عند الاستئناف', () async {
    final s = await store.start(plan(0));
    var c = s.cursor.tick(30);
    c = await store.advance(s.sessionId, plan(0), c);
    await store.checkpoint(s.sessionId, c.tick(42));
    final active = await store.loadActive();
    expect(active!.cursor.stepIndex, 1);
    expect(active.cursor.stepElapsedSec, 42);
    expect(active.cursor.totalElapsedSec, 30);
  });

  test('إنهاء جلسة كاملة يسجل الدرس منجزاً، والجلسة لم تعد جارية', () async {
    final p = plan(0);
    final s = await store.start(p);
    var c = s.cursor;
    while (!c.isComplete) {
      c = await store.advance(s.sessionId, p, c.tick(10));
    }
    expect(await store.loadActive(), isNull);
    expect(await store.completedLessonIds(), {'a2_1.u01.l1'});
    // حدث البدء + 7 خطوات + حدث الإنهاء
    expect(await log.count(), 9);
    final done = (await db.select(db.events).get()).last;
    expect(done.type, SessionEvents.completed);
    expect(jsonDecode(done.payload)['totalElapsedSec'], 70);
  });

  test('جلسة الحد الأدنى لا تنقل إلى الدرس التالي', () async {
    final p = plan(0, SessionMode.minimum);
    final s = await store.start(p);
    var c = s.cursor;
    while (!c.isComplete) {
      c = await store.advance(s.sessionId, p, c);
    }
    expect(await store.completedLessonIds(), isEmpty);
  });

  test('بدء جلسة جديدة يغلق القديمة غير المكتملة', () async {
    final first = await store.start(plan(0));
    final second = await store.start(plan(1));
    final active = await store.loadActive();
    expect(active!.sessionId, second.sessionId);
    expect(active.sessionId, isNot(first.sessionId));
  });

  test('الجمل الشخصية والتأمل ونسخ نص الشريك تُحفظ أحداثاً', () async {
    final s = await store.start(plan(0));
    await store.recordPersonalSentence(s.sessionId, 'a2_1.u01.c05', 'I live in Nuseirat.');
    await store.recordReflection(s.sessionId,
        whatWorked: 'التعريف بنفسي', missingPhrase: 'كيف أقول: منذ متى؟', mood: 4);
    await store.recordPartnerPromptCopied(s.sessionId, 'a2_1.u01.s1');
    final types = [for (final e in await db.select(db.events).get()) e.type];
    expect(types, [
      SessionEvents.started,
      SessionEvents.personalSentence,
      SessionEvents.reflection,
      SessionEvents.partnerPromptCopied,
    ]);
    final sentence = (await db.select(db.events).get())[1];
    expect(jsonDecode(sentence.payload)['text'], 'I live in Nuseirat.');
  });

  test('إغلاق التطبيق قسراً ثم فتحه يستأنف من الخطوة نفسها', () async {
    final dir = await Directory.systemTemp.createTemp('talaqa-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/talaqa.sqlite');

    // التشغيل الأول: جلسة وصلت إلى الخطوة 3 بعد 25 ثانية فيها.
    final (db1, s1, _) = await _open(NativeDatabase(file, setup: configureNativeSqlite));
    final started = await s1.start(plan(2));
    var c = started.cursor;
    c = await s1.advance(started.sessionId, plan(2), c.tick(400));
    c = await s1.advance(started.sessionId, plan(2), c.tick(470));
    await s1.checkpoint(started.sessionId, c.tick(25));
    await db1.close();

    // التشغيل الثاني على الملف نفسه.
    final (db2, s2, _) = await _open(NativeDatabase(file, setup: configureNativeSqlite));
    addTearDown(db2.close);
    final resumed = await s2.loadActive();
    expect(resumed!.sessionId, started.sessionId);
    expect(resumed.lessonId, 'a2_1.u01.l3');
    expect(resumed.cursor.stepIndex, 2);
    expect(resumed.cursor.stepElapsedSec, 25);
    expect(resumed.cursor.totalElapsedSec, 870);
  });
}
