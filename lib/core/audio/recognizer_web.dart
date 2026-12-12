import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'audio_services.dart';

/// محرك التعرّف المدمج في المتصفح (Web Speech API): Safari على iPhone وChrome وEdge.
/// لا يعطي توقيت كل كلمة، فنقيس زمن أول كلمة فقط.
Recognizer createPlatformRecognizer() => WebSpeechRecognizer();

extension type _Rec(JSObject _) implements JSObject {
  external set lang(String v);
  external set continuous(bool v);
  external set interimResults(bool v);
  external set onresult(JSFunction? f);
  external set onend(JSFunction? f);
  external set onerror(JSFunction? f);
  external void start();
  external void stop();
  external void abort();
}

extension type _ResultEvent(JSObject _) implements JSObject {
  external int get resultIndex;
  external _ResultList get results;
}

extension type _ResultList(JSObject _) implements JSObject {
  external int get length;
  external _Result item(int i);
}

extension type _Result(JSObject _) implements JSObject {
  external bool get isFinal;
  external _Alternative item(int i);
}

extension type _Alternative(JSObject _) implements JSObject {
  external String get transcript;
}

class WebSpeechRecognizer implements Recognizer {
  JSFunction? get _ctor {
    final g = globalContext;
    for (final name in ['SpeechRecognition', 'webkitSpeechRecognition']) {
      if (g.has(name)) return g[name] as JSFunction;
    }
    return null;
  }

  _Rec? _rec;
  final _finals = <int, String>{};
  String _interim = '';
  Stopwatch? _clock;
  double? _firstWord;
  Completer<void>? _ended;

  @override
  bool get available => _ctor != null;

  @override
  String get engine => 'web_speech';

  String get _text => [..._finals.values, _interim].where((s) => s.trim().isNotEmpty).join(' ').trim();

  @override
  Future<void> start({required String lang, void Function(String partial)? onPartial}) async {
    final ctor = _ctor;
    if (ctor == null) return;
    await cancel();
    _finals.clear();
    _interim = '';
    _firstWord = null;
    _ended = Completer<void>();
    _clock = Stopwatch()..start();
    final rec = _Rec(ctor.callAsConstructor<JSObject>())
      ..lang = lang
      ..continuous = true
      ..interimResults = true;
    rec.onresult = ((JSObject e) {
      final ev = _ResultEvent(e);
      final interim = StringBuffer();
      for (var i = ev.resultIndex; i < ev.results.length; i++) {
        final r = ev.results.item(i);
        final t = r.item(0).transcript;
        if (r.isFinal) {
          _finals[i] = t;
        } else {
          interim.write(t);
        }
      }
      _interim = interim.toString();
      if (_firstWord == null && _text.isNotEmpty) _firstWord = _clock!.elapsedMilliseconds / 1000;
      onPartial?.call(_text);
    }).toJS;
    void done() {
      if (!(_ended?.isCompleted ?? true)) _ended!.complete();
    }

    rec.onend = ((JSObject _) => done()).toJS;
    rec.onerror = ((JSObject _) => done()).toJS;
    _rec = rec;
    rec.start();
  }

  @override
  Future<({String text, double? firstWordSec})> stop({required Duration grace}) async {
    final rec = _rec;
    if (rec == null) return (text: '', firstWordSec: null);
    try {
      rec.stop();
    } catch (_) {}
    await _ended?.future.timeout(grace, onTimeout: () {});
    _rec = null;
    return (text: _text, firstWordSec: _firstWord);
  }

  @override
  Future<void> cancel() async {
    final rec = _rec;
    _rec = null;
    if (rec == null) return;
    try {
      rec.abort();
    } catch (_) {}
  }
}
