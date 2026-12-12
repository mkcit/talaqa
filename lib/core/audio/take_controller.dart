import 'dart:async';

import 'package:flutter/foundation.dart';

import 'audio_config.dart';
import 'audio_services.dart';
import 'wav.dart';

enum TakeState { idle, listening, processing, failed }

/// يدير محاولة نطق واحدة: يشغّل التسجيل والتعرّف معاً، ويوقفهما يدوياً أو عند
/// الحد الأقصى. إن فشل أحدهما يكمل بالآخر؛ وإن فشلا معاً يبلّغ بالسبب.
class TakeController extends ChangeNotifier {
  TakeController({required this.recorder, required this.recognizer, required this.config, required this.maxSec});

  final Recorder recorder;
  final Recognizer recognizer;
  final AudioConfig config;
  final int maxSec;

  TakeState state = TakeState.idle;
  String partial = '';
  int elapsedSec = 0;

  bool _recording = false;
  bool _recognizing = false;
  Stopwatch? _clock;
  Timer? _ticker;
  Completer<Take?>? _result;

  /// يبدأ الاستماع، ويعيد المحاولة حين تنتهي (أو null إن أُلغيت أو فشلت).
  Future<Take?> start() async {
    if (state == TakeState.listening || state == TakeState.processing) return null;
    partial = '';
    elapsedSec = 0;
    _result = Completer<Take?>();
    _recognizing = false;
    _recording = false;
    if (recognizer.available) {
      try {
        await recognizer.start(lang: config.recognitionLang, onPartial: (p) {
          partial = p;
          notifyListeners();
        });
        _recognizing = true;
      } catch (_) {}
    }
    try {
      if (await recorder.hasPermission()) {
        await recorder.start();
        _recording = true;
      }
    } catch (_) {}
    if (!_recording && !_recognizing) {
      state = TakeState.failed;
      notifyListeners();
      _result!.complete(null);
      return _result!.future;
    }
    _clock = Stopwatch()..start();
    state = TakeState.listening;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSec++;
      notifyListeners();
      if (elapsedSec >= maxSec) unawaited(stop());
    });
    notifyListeners();
    return _result!.future;
  }

  Future<void> stop() async {
    if (state != TakeState.listening) return;
    state = TakeState.processing;
    _ticker?.cancel();
    final duration = _clock!.elapsedMilliseconds / 1000;
    notifyListeners();
    final heard = _recognizing
        ? await recognizer.stop(grace: Duration(milliseconds: config.stopGraceMs))
        : (text: '', firstWordSec: null);
    Uint8List? wav;
    if (_recording) {
      try {
        final pcm = await recorder.stop();
        if (pcm.isNotEmpty) wav = pcm16ToWav(pcm, sampleRate: config.sampleRate);
      } catch (_) {}
    }
    state = TakeState.idle;
    notifyListeners();
    _result?.complete(Take(
      durationSec: duration,
      wav: wav,
      transcript: _recognizing ? heard.text : null,
      firstWordSec: heard.firstWordSec,
      engine: _recognizing ? recognizer.engine : 'none',
    ));
  }

  Future<void> cancel() async {
    _ticker?.cancel();
    if (state == TakeState.listening) {
      await recognizer.cancel();
      await recorder.cancel();
    }
    state = TakeState.idle;
    if (!(_result?.isCompleted ?? true)) _result!.complete(null);
  }

  @override
  void dispose() {
    unawaited(cancel());
    super.dispose();
  }
}
