import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'clip_element.dart';
import 'wav.dart';

ClipElement? createClipElement() => _WebClipElement();

class _WebClipElement implements ClipElement {
  final _el = web.HTMLAudioElement()..preload = 'auto';
  bool _unlocked = false;
  Completer<bool>? _playing;
  String? _blobUrl;

  _WebClipElement() {
    _el.onended = ((web.Event _) => _finish(true)).toJS;
    _el.onerror = ((web.Event _) => _finish(false)).toJS;
  }

  void _finish(bool ok) {
    final p = _playing;
    if (p != null && !p.isCompleted) p.complete(ok);
  }

  String _blob(Uint8List bytes, String type) {
    if (_blobUrl case final old?) web.URL.revokeObjectURL(old);
    return _blobUrl = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: type)));
  }

  @override
  void unlock() {
    if (_unlocked || (_playing != null && !_playing!.isCompleted)) return;
    // عُشر ثانية من الصمت، بتردد 16 كيلوهرتز وعينات 16 بت.
    _el.src = _blob(pcm16ToWav(Uint8List(3200), sampleRate: 16000), 'audio/wav');
    _el.play().toDart.then((_) => _unlocked = true, onError: (_) => false);
  }

  @override
  Future<bool> play({Uint8List? bytes, String? url, String mimeType = 'audio/mpeg', double rate = 1}) async {
    _finish(true);
    final done = _playing = Completer<bool>();
    _el.src = bytes != null ? _blob(bytes, mimeType) : url!;
    _el.playbackRate = rate;
    try {
      await _el.play().toDart;
      _unlocked = true;
    } catch (_) {
      // رفض المتصفح، أو بدّل مقطع أحدث المصدر قبل أن يبدأ هذا.
      if (!done.isCompleted) done.complete(false);
    }
    return done.future;
  }

  @override
  void stop() {
    _el.pause();
    _finish(true);
  }
}
