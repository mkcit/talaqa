import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'audio_config.dart';
import 'audio_services.dart';
import 'device_audio.dart';
import 'recognizer_stub.dart' if (dart.library.js_interop) 'recognizer_web.dart';
import 'recording_store.dart';
import 'speech_manifest.dart';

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

/// كل ما تحتاجه الخطوات الصوتية. يُمرَّر إلى الشاشات كما يُمرَّر MemoryDeps،
/// فتستبدله الاختبارات بنسخ مزيّفة بلا ميكروفون.
class AudioDeps {
  const AudioDeps({
    required this.config,
    required this.speaker,
    required this.recorder,
    required this.recognizer,
    required this.store,
  });
  final AudioConfig config;
  final Speaker speaker;
  final Recorder recorder;
  final Recognizer recognizer;
  final RecordingStore store;
}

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
  final speaker = ClipSpeaker(
    manifest: await ref.watch(speechManifestProvider.future),
    fallback: DeviceSpeaker(config, await ref.watch(speechProfileProvider.future)),
    config: config,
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
  );
});
