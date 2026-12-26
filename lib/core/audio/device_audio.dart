import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:record/record.dart';

import 'audio_config.dart';
import 'audio_services.dart';
import 'audio_packs.dart';
import 'speech_manifest.dart';
import 'speech_rate.dart';
import 'voice_choice.dart';

/// صوت الجهاز عبر flutter_tts. سرعة «عادي» تختلف بين المنصات:
/// على iOS نصف المقياس هو السرعة الطبيعية، وعلى غيره 1.0.
class DeviceSpeaker implements Speaker {
  DeviceSpeaker(this._config, this._profile, this._rate);
  final AudioConfig _config;
  final SpeechProfile _profile;
  final SpeechRate _rate;
  final _tts = FlutterTts();
  bool _ready = false;

  double get _normal => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? 0.5 : 1.0;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage(_config.ttsLang);
    await _tts.awaitSpeakCompletion(true);
    // على الآيفون تصل قائمة الأصوات متأخرة: نعيد المحاولة قليلاً قبل الاختيار.
    for (var i = 0; i < 5; i++) {
      final voice = pickVoice(await _voices(), hints: _config.voiceHints, excluded: _config.excludedVoices);
      if (voice != null) {
        await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
        _ready = true;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    _ready = true;
  }

  Future<List<DeviceVoice>> _voices() async {
    try {
      final raw = await _tts.getVoices as List<dynamic>? ?? const [];
      return [
        for (final v in raw)
          if (v is Map && v['name'] is String && v['locale'] is String) (name: v['name'] as String, locale: v['locale'] as String),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    await _init();
    await _tts.stop();
    final r = (_profile.deviceRate(_config.deviceVoiceWpm, slow: slow) * _rate.value).clamp(0.4, 1.6);
    await _tts.setSpeechRate(_normal * r);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}

/// تسجيل PCM أحادي 16 كيلوهرتز عبر حزمة record، يُجمَع في الذاكرة ثم يُحفظ
/// في قاعدة البيانات دفعة واحدة.
class DeviceRecorder implements Recorder {
  DeviceRecorder(this._config);
  final AudioConfig _config;
  final _rec = AudioRecorder();
  StreamSubscription<Uint8List>? _sub;
  BytesBuilder _bytes = BytesBuilder(copy: false);

  @override
  Future<bool> hasPermission() => _rec.hasPermission();

  @override
  Future<void> start() async {
    await cancel();
    _bytes = BytesBuilder(copy: false);
    final stream = await _rec.startStream(RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: _config.sampleRate,
      numChannels: 1,
      echoCancel: true,
      noiseSuppress: true,
    ));
    _sub = stream.listen(_bytes.add);
  }

  @override
  Future<Uint8List> stop() async {
    await _rec.stop();
    await _sub?.cancel();
    _sub = null;
    return _bytes.takeBytes();
  }

  @override
  Future<void> cancel() async {
    await _sub?.cancel();
    _sub = null;
    if (await _rec.isRecording()) await _rec.stop();
  }
}

/// يشغّل المقطع العصبي الجاهز إن وُجد للنص، وإلا يقرؤه بصوت الجهاز.
class ClipSpeaker implements Speaker {
  ClipSpeaker({required this.manifest, required this.packs, required this.fallback, required this.config, required this.rate});
  final SpeechManifest manifest;
  final AudioPackStore packs;
  final Speaker fallback;
  final AudioConfig config;
  final SpeechRate rate;
  final _player = AudioPlayer();
  Completer<void>? _playing;

  @override
  Future<void> speak(String text, {bool slow = false, String? speaker}) async {
    final file = manifest.fileFor(text, slow: slow, speaker: speaker);
    // بلا مقطع جاهز، أو حزمة المرحلة لم تُنزَّل بعد: صوت الجهاز.
    final source = file == null ? null : await packs.sourceFor(file);
    if (source == null) return fallback.speak(text, slow: slow);
    await stop();
    final done = _playing = Completer<void>();
    final subs = [
      _player.onPlayerComplete.listen((_) => _finish(done)),
      _player.onPlayerStateChanged.listen((s) {
        if (s == PlayerState.stopped) _finish(done);
      }),
    ];
    try {
      // الملف بسرعة المرحلة (عادية أو بطيئة)، ثم يُضرب في سرعة المتعلم مع حفظ طبقة الصوت.
      await _player.play(source);
      if (rate.value != 1.0) await _player.setPlaybackRate(rate.value);
      await done.future;
    } catch (_) {
      // إن تعذّر تشغيل الملف (تنسيق أو شبكة) لا نترك المتعلم بلا صوت.
      if (!done.isCompleted) await fallback.speak(text, slow: slow);
    } finally {
      _finish(done);
      for (final s in subs) {
        await s.cancel();
      }
    }
  }

  void _finish(Completer<void> c) {
    if (!c.isCompleted) c.complete();
  }

  @override
  Future<void> stop() async {
    final p = _playing;
    if (p != null && !p.isCompleted) {
      await _player.stop();
      _finish(p);
    }
    await fallback.stop();
  }
}
