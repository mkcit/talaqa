import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:talaqa/core/audio/audio_config.dart';
import 'package:talaqa/core/audio/audio_providers.dart';
import 'package:talaqa/core/audio/audio_services.dart';
import 'package:talaqa/core/audio/recording_store.dart';
import 'package:talaqa/core/audio/speech_rate.dart';

final audioConfig =
    AudioConfig.fromJson(jsonDecode(File('assets/config/audio.config.json').readAsStringSync()) as Map<String, dynamic>);

class FakeSpeaker implements Speaker {
  final spoken = <(String, bool)>[];
  @override
  Future<void> speak(String text, {bool slow = false}) async => spoken.add((text, slow));
  @override
  Future<void> stop() async {}
}

class FakeRecorder implements Recorder {
  FakeRecorder({this.permission = true, this.failStart = false, Uint8List? pcm}) : pcm = pcm ?? Uint8List(3200);
  bool permission;
  bool failStart;
  Uint8List pcm;
  bool recording = false;
  int cancels = 0;

  @override
  Future<bool> hasPermission() async => permission;
  @override
  Future<void> start() async {
    if (failStart) throw StateError('mic busy');
    recording = true;
  }

  @override
  Future<Uint8List> stop() async {
    recording = false;
    return pcm;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    recording = false;
  }
}

/// يعيد ما ضُبط في [heard]، ويمرّره جزئياً عند البدء إن طُلب.
class FakeRecognizer implements Recognizer {
  FakeRecognizer({this.available = true, this.heard = '', this.firstWordSec, this.failStart = false});
  @override
  bool available;
  String heard;
  double? firstWordSec;
  bool failStart;
  void Function(String)? _onPartial;
  int cancels = 0;

  void emitPartial(String p) => _onPartial?.call(p);

  @override
  String get engine => 'fake';
  @override
  Future<void> start({required String lang, void Function(String partial)? onPartial}) async {
    if (failStart) throw StateError('no speech service');
    _onPartial = onPartial;
  }

  @override
  Future<({String text, double? firstWordSec})> stop({required Duration grace}) async =>
      (text: heard, firstWordSec: firstWordSec);
  @override
  Future<void> cancel() async => cancels++;
}

class SavedTake {
  SavedTake(this.contextType, this.contextId, this.take, this.metrics, this.extra);
  final String contextType;
  final String contextId;
  final Take take;
  final Map<String, double> metrics;
  final Map<String, Object?> extra;
}

class FakeRecordingStore implements RecordingStore {
  final saved = <SavedTake>[];
  @override
  Future<String> save({
    required String contextType,
    required String contextId,
    required Take take,
    Map<String, double> metrics = const {},
    Map<String, Object?> extra = const {},
  }) async {
    saved.add(SavedTake(contextType, contextId, take, metrics, extra));
    return 'rec-${saved.length}';
  }
}

class FakeAudio {
  FakeAudio({FakeRecognizer? recognizer, FakeRecorder? recorder})
      : recognizer = recognizer ?? FakeRecognizer(),
        recorder = recorder ?? FakeRecorder();
  final speaker = FakeSpeaker();
  final FakeRecognizer recognizer;
  final FakeRecorder recorder;
  final store = FakeRecordingStore();
  final savedRates = <double>[];
  late final rate = SpeechRate(1.0, min: audioConfig.rateMin, max: audioConfig.rateMax, step: audioConfig.rateStep, save: (v) async => savedRates.add(v));

  AudioDeps get deps => AudioDeps(
        config: audioConfig,
        speaker: speaker,
        recorder: recorder,
        recognizer: recognizer,
        store: store,
        rate: rate,
        profile: const SpeechProfile(stageCode: 'A2.1', wpm: 115, slowWpm: 90),
      );
}
