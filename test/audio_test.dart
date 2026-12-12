import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaqa/core/audio/audio_config.dart';
import 'package:talaqa/core/audio/audio_services.dart';
import 'package:talaqa/core/audio/recording_store.dart';
import 'package:talaqa/core/audio/speech_rate.dart';
import 'package:talaqa/core/audio/take_controller.dart';
import 'package:talaqa/core/audio/wav.dart';
import 'package:talaqa/core/db/database.dart';
import 'package:talaqa/core/db/event_log.dart';

import 'support/fake_audio.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('WAV', () {
    test('ترويسة صحيحة لـ PCM أحادي 16 كيلوهرتز', () {
      final pcm = Uint8List.fromList(List.generate(32000, (i) => i % 256)); // ثانية واحدة
      final wav = pcm16ToWav(pcm, sampleRate: 16000);
      final h = ByteData.sublistView(wav, 0, 44);
      expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
      expect(ascii.decode(wav.sublist(8, 12)), 'WAVE');
      expect(h.getUint32(4, Endian.little), 36 + 32000);
      expect(h.getUint16(22, Endian.little), 1, reason: 'أحادي');
      expect(h.getUint32(24, Endian.little), 16000);
      expect(h.getUint32(28, Endian.little), 32000, reason: 'بايت في الثانية');
      expect(h.getUint16(34, Endian.little), 16);
      expect(h.getUint32(40, Endian.little), 32000);
      expect(wav.sublist(44), pcm);
      expect(pcm16Seconds(pcm.length, sampleRate: 16000), 1.0);
    });
  });

  group('إعدادات الصوت', () {
    test('الملف الحالي صالح', () {
      expect(audioConfig.sampleRate, 16000);
      expect(audioConfig.deviceVoiceWpm, greaterThan(100));
    });
    test('سرعة صوت الجهاز تتبع المرحلة، والبطيء أبطأ، وفي حدود', () {
      final j = _read('assets/config/speech.profiles.json');
      final a2 = SpeechProfile.fromProfiles(j, 'A2.1');
      final c1 = SpeechProfile.fromProfiles(j, 'C1');
      expect(a2.deviceRate(175, slow: false), closeTo(115 / 175, 1e-9));
      expect(a2.deviceRate(175, slow: true), lessThan(a2.deviceRate(175, slow: false)));
      expect(c1.deviceRate(175, slow: false), 1.0);
      expect(SpeechProfile(stageCode: 'x', wpm: 10, slowWpm: 5).deviceRate(175, slow: true), 0.5);
      expect(() => SpeechProfile.fromProfiles(j, 'Z9'), throwsFormatException);
      expect(audioConfig.maxFinalTaskSec, greaterThan(audioConfig.maxTakeSec));
    });
    test('حقل ناقص أو من نوع خاطئ يُرفض', () {
      final j = _read('assets/config/audio.config.json');
      expect(() => AudioConfig.fromJson({...j}..remove('sampleRate')), throwsFormatException);
      expect(() => AudioConfig.fromJson({...j, 'ttsLang': 3}), throwsFormatException);
    });
  });

  group('سرعة الصوت', () {
    test('ضمن الحدود وبخطوات ثابتة، وتُحفظ، وتُترجم إلى كلمات في الدقيقة', () async {
      final saved = <double>[];
      final r = SpeechRate(1.0, min: audioConfig.rateMin, max: audioConfig.rateMax, step: audioConfig.rateStep, save: (v) async => saved.add(v));
      await r.set(1.33);
      expect(r.value, 1.35);
      await r.set(9);
      expect(r.value, audioConfig.rateMax);
      await r.set(0.1);
      expect(r.value, audioConfig.rateMin);
      expect(saved, [1.35, audioConfig.rateMax, audioConfig.rateMin]);
      await r.set(1.4);
      expect(r.wpm(115), 161);
      expect(SpeechRate(double.nan, min: 0.75, max: 1.75, step: 0.05, save: (_) async {}).value, 1.0);
      expect(audioConfig.rateDefault, 1.0);
      expect(audioConfig.rateSampleText, isNotEmpty);
    });
  });

  group('محاولة النطق', () {
    TakeController make(FakeAudio a, {int maxSec = 30}) =>
        TakeController(recorder: a.recorder, recognizer: a.recognizer, config: audioConfig, maxSec: maxSec);

    test('التسجيل والتعرّف معاً: نص وزمن أول كلمة وملف WAV', () async {
      final a = FakeAudio(recognizer: FakeRecognizer(heard: 'nice to meet you', firstWordSec: 1.4));
      final c = make(a);
      final future = c.start();
      await Future<void>.delayed(Duration.zero);
      expect(c.state, TakeState.listening);
      a.recognizer.emitPartial('nice to');
      expect(c.partial, 'nice to');
      await c.stop();
      final take = (await future)!;
      expect(take.transcript, 'nice to meet you');
      expect(take.firstWordSec, 1.4);
      expect(take.engine, 'fake');
      expect(take.wav!.length, 44 + 3200);
      expect(take.heardSomething, isTrue);
      expect(c.state, TakeState.idle);
    });

    test('بلا محرك تعرّف: يُحفظ الصوت ويبقى النص فارغاً (null)', () async {
      final a = FakeAudio(recognizer: FakeRecognizer(available: false));
      final c = make(a);
      final future = c.start();
      await Future<void>.delayed(Duration.zero);
      await c.stop();
      final take = (await future)!;
      expect(take.transcript, isNull);
      expect(take.engine, 'none');
      expect(take.wav, isNotNull);
      expect(take.heardSomething, isFalse);
    });

    test('الميكروفون مرفوض لكن التعرّف يعمل: نص بلا ملف', () async {
      final a = FakeAudio(recognizer: FakeRecognizer(heard: 'hello'), recorder: FakeRecorder(permission: false));
      final c = make(a);
      final future = c.start();
      await Future<void>.delayed(Duration.zero);
      await c.stop();
      final take = (await future)!;
      expect(take.wav, isNull);
      expect(take.transcript, 'hello');
    });

    test('فشل الاثنين: حالة فشل ونتيجة فارغة', () async {
      final a = FakeAudio(recognizer: FakeRecognizer(failStart: true), recorder: FakeRecorder(failStart: true));
      final c = make(a);
      expect(await c.start(), isNull);
      expect(c.state, TakeState.failed);
    });

    test('يتوقف وحده عند الحد الأقصى', () {
      fakeAsync((fa) {
        final a = FakeAudio(recognizer: FakeRecognizer(heard: 'hi'));
        final c = make(a, maxSec: 3);
        Take? take;
        c.start().then((t) => take = t);
        fa.flushMicrotasks();
        fa.elapse(const Duration(seconds: 2));
        expect(c.elapsedSec, 2);
        expect(take, isNull);
        fa.elapse(const Duration(seconds: 1));
        fa.flushMicrotasks();
        expect(take, isNotNull);
        expect(c.state, TakeState.idle);
      });
    });

    test('الإلغاء يوقف الميكروفون ويعيد null', () async {
      final a = FakeAudio();
      final c = make(a);
      final future = c.start();
      await Future<void>.delayed(Duration.zero);
      await c.cancel();
      expect(await future, isNull);
      expect(a.recorder.cancels, 1);
      expect(a.recognizer.cancels, 1);
      // بدء محاولة ثانية أثناء الاستماع يُتجاهل
      final again = c.start();
      await Future<void>.delayed(Duration.zero);
      expect(await c.start(), isNull);
      await c.stop();
      expect(await again, isNotNull);
    });
  });

  group('حفظ التسجيلات', () {
    late AppDatabase db;
    late EventLog log;
    late DriftRecordingStore store;
    final assessment = AssessmentConfig.fromJson(_read('assets/config/assessment.config.json'));

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory(setup: configureNativeSqlite));
      log = EventLog(db);
      store = DriftRecordingStore(db, log, await log.ensureLearner(), assessment);
    });
    tearDown(() => db.close());

    test('الصوت والنص في القاعدة، والمؤشر المعروف يُحوَّل إلى مستوى، والحدث يُسجَّل', () async {
      final wav = pcm16ToWav(Uint8List(320), sampleRate: 16000);
      final id = await store.save(
        contextType: 'shadowing',
        contextId: 'a2_1.u01.t1#0',
        take: Take(durationSec: 3.2, wav: wav, transcript: 'hi I am Omar', firstWordSec: 0.8, engine: 'web_speech'),
        metrics: {'shadowingClarityPct': 78, 'notAMetric': 5, 'responseLatencySec': double.nan},
        extra: {'reference': 'Hi, I am Omar.'},
      );
      final rec = await db.select(db.recordings).getSingle();
      expect(rec.id, id);
      expect(rec.filePath, 'db');
      expect(rec.codec, 'wav/pcm16/16k');
      expect(rec.durationSec, 3.2);
      final data = await db.select(db.recordingData).getSingle();
      expect(data.wav, wav);
      expect(data.transcript, 'hi I am Omar');
      expect(data.engine, 'web_speech');

      final samples = await db.select(db.metricSamples).get();
      expect(samples.map((m) => m.metricKey), ['shadowingClarityPct'], reason: 'المجهول وغير الرقمي لا يُحفظان');
      final spec = assessment.metrics['shadowingClarityPct']!;
      expect(samples.single.levelValue, toLevelValue(78, spec.thresholds, scaleMin: assessment.scaleMin));
      expect(samples.single.configVersion, assessment.version);

      final ev = await db.select(db.events).get();
      final saved = ev.singleWhere((e) => e.type == RecordingEvents.saved);
      final payload = jsonDecode(saved.payload) as Map<String, dynamic>;
      expect(payload['recordingId'], id);
      expect(payload['reference'], 'Hi, I am Omar.');
      expect(payload['firstWordSec'], 0.8);
    });

    test('بلا صوت (الميكروفون مرفوض): الصف يُحفظ ورمز الترميز none', () async {
      await store.save(contextType: 'task', contextId: 'x', take: const Take(durationSec: 10, engine: 'none'));
      expect((await db.select(db.recordings).getSingle()).codec, 'none');
      expect((await db.select(db.recordingData).getSingle()).wav, isNull);
    });
  });

  test('قاعدة من الدفعة 2 (الإصدار 3) تُرقّى إلى 4 وتقبل التسجيلات', () async {
    final dir = await Directory.systemTemp.createTemp('talaqa-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/talaqa.sqlite');
    final old = AppDatabase(NativeDatabase(file, setup: configureNativeSqlite));
    final oldLog = EventLog(old);
    await oldLog.append(learnerId: await oldLog.ensureLearner(), type: 'session_started');
    await old.customStatement('DROP TABLE recording_data');
    await old.customStatement('PRAGMA user_version = 3');
    await old.close();

    final db = AppDatabase(NativeDatabase(file, setup: configureNativeSqlite));
    addTearDown(db.close);
    final log = EventLog(db);
    expect(await log.count(), 1);
    final store = DriftRecordingStore(
        db, log, await log.ensureLearner(), AssessmentConfig.fromJson(_read('assets/config/assessment.config.json')));
    await store.save(contextType: 'task', contextId: 'x', take: const Take(durationSec: 1, engine: 'none'));
    expect((await db.select(db.recordingData).get()).length, 1);
  });
}
