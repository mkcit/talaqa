import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'audio_config.dart';
import 'audio_packs.dart';
import 'audio_services.dart';
import 'device_audio.dart';
import 'recognizer_stub.dart' if (dart.library.js_interop) 'recognizer_web.dart';
import 'recording_store.dart';
import 'speech_manifest.dart';
import 'speech_rate.dart';
import '../db/database.dart';

abstract final class AudioAssets {
  static const config = 'assets/config/audio.config.json';
  static const manifest = 'assets/audio/manifest.json';
  static const profiles = 'assets/config/speech.profiles.json';
}

/// سرعة كلام المرحلة الحالية (من المحتوى المحمّل).
final speechProfileProvider = FutureProvider<SpeechProfile>((ref) async {
  final content = await ref.watch(contentStatusProvider.future);
  final text = await ref.read(assetReaderProvider)(AudioAssets.profiles);
  return SpeechProfile.fromProfiles(jsonDecode(text) as Map<String, dynamic>, content.stage?.code ?? 'A2.1');
});

/// فهرس المقاطع الجاهزة؛ إن غاب أو تلف يُقرأ كل شيء بصوت الجهاز.
final speechManifestProvider = FutureProvider<SpeechManifest>((ref) async {
  try {
    final text = await ref.read(assetReaderProvider)(AudioAssets.manifest);
    return SpeechManifest.fromJson(jsonDecode(text) as Map<String, dynamic>);
  } catch (_) {
    return SpeechManifest.empty;
  }
});

/// مكان المقاطع: الموقع على الويب، وحزم المراحل المنزّلة في التطبيق المثبّت.
final audioPackStoreProvider = FutureProvider<AudioPackStore>(
  (ref) async => createAudioPackStore(await ref.watch(audioConfigProvider.future)),
);

/// حالة حزمة صوت مرحلة؛ null إن لم يكن لها صوت مولَّد.
final packStateProvider = FutureProvider.family<({AudioPack pack, PackState state})?, String>((ref, stageId) async {
  final pack = (await ref.watch(speechManifestProvider.future)).packs[stageId];
  if (pack == null) return null;
  return (pack: pack, state: await (await ref.watch(audioPackStoreProvider.future)).state(pack));
});

/// كل ما تحتاجه الخطوات الصوتية. يُمرَّر إلى الشاشات كما يُمرَّر MemoryDeps،
/// فتستبدله الاختبارات بنسخ مزيّفة بلا ميكروفون.
class AudioDeps {
  const AudioDeps({
    required this.config,
    required this.speaker,
    required this.recorder,
    required this.recognizer,
    required this.store,
    required this.rate,
    required this.profile,
    this.prefetchUnit = _noPrefetch,
  });

  static Future<void> _noPrefetch(String unitId) async {}

  /// يجلب مقاطع الوحدة مسبقاً عند بدء الجلسة (على الويب).
  final Future<void> Function(String unitId) prefetchUnit;
  final AudioConfig config;
  final Speaker speaker;
  final Recorder recorder;
  final Recognizer recognizer;
  final RecordingStore store;

  /// سرعة الصوت التي اختارها المتعلم.
  final SpeechRate rate;

  /// سرعة المرحلة، لعرض السرعة بالكلمات في الدقيقة.
  final SpeechProfile profile;
}

abstract final class SettingKeys {
  // v2: بعد تحويل المقاطع إلى السرعة الطبيعية يبدأ المضاعِف من جديد، فالقيمة القديمة كانت لتعويض بطء مصطنع.
  static const speechRate = 'speechRate.v2';
}

/// سرعة الصوت المحفوظة في إعدادات الجهاز.
final speechRateProvider = FutureProvider<SpeechRate>((ref) async {
  final config = await ref.watch(audioConfigProvider.future);
  final db = ref.watch(databaseProvider);
  final key = learnerKey(SettingKeys.speechRate, await ref.watch(learnerIdProvider.future));
  final row = await (db.select(db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
  return SpeechRate(
    double.tryParse(row?.value ?? '') ?? config.rateDefault,
    min: config.rateMin,
    max: config.rateMax,
    step: config.rateStep,
    save: (v) =>
        db.into(db.appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: v.toString())),
  );
});

final audioConfigProvider = FutureProvider<AudioConfig>((ref) async {
  final text = await ref.read(assetReaderProvider)(AudioAssets.config);
  return AudioConfig.fromJson(jsonDecode(text) as Map<String, dynamic>);
});

/// يحفظ التسجيلات (والنصوص الملصوقة) ومؤشراتها.
final recordingStoreProvider = FutureProvider<RecordingStore>((ref) async {
  final learner = await ref.watch(learnerIdProvider.future);
  final assessment = await ref.watch(assessmentConfigProvider.future);
  return DriftRecordingStore(ref.watch(databaseProvider), ref.watch(eventLogProvider), learner, assessment);
});

final audioDepsProvider = FutureProvider<AudioDeps>((ref) async {
  final config = await ref.watch(audioConfigProvider.future);
  final rate = await ref.watch(speechRateProvider.future);
  final profile = await ref.watch(speechProfileProvider.future);
  final manifest = await ref.watch(speechManifestProvider.future);
  final packs = await ref.watch(audioPackStoreProvider.future);
  final speaker = ClipSpeaker(
    manifest: manifest,
    packs: packs,
    fallback: DeviceSpeaker(config, profile, rate),
    config: config,
    rate: rate,
  );
  final recorder = DeviceRecorder(config);
  ref.onDispose(() {
    speaker.stop();
    recorder.cancel();
  });
  return AudioDeps(
    config: config,
    speaker: speaker,
    recorder: recorder,
    recognizer: createPlatformRecognizer(),
    store: await ref.watch(recordingStoreProvider.future),
    rate: rate,
    profile: profile,
    prefetchUnit: (unitId) => packs.prefetch(manifest.filesOfUnit(unitId)),
  );
});
