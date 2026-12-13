import 'dart:js_interop';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:web/web.dart' as web;

import 'audio_config.dart';
import 'audio_packs.dart';
import 'speech_manifest.dart';

AudioPackStore createPlatformPackStore(AudioConfig config) => _WebPackStore(config);

/// على الويب تُنشر المقاطع ملفاتٍ عادية بجانب الصفحة. عند بدء جلسة تُجلب مقاطع الوحدة
/// إلى الذاكرة (حوالي 6 ميغابايت)، فتُشغَّل فوراً دون انتظار الشبكة عند كل جملة.
class _WebPackStore implements AudioPackStore {
  _WebPackStore(this.config);
  final AudioConfig config;

  /// المقاطع الموجودة في الذاكرة، والجاري جلبها.
  final _bytes = <String, Uint8List>{};
  final _pending = <String, Future<void>>{};

  /// عدد الطلبات المتزامنة؛ أكثر من ذلك يزاحم ما يُشغَّل الآن.
  static const _parallel = 6;

  String _url(String rel) => Uri.base.resolve('${config.clipsDir}$rel').toString();

  @override
  bool get streams => true;

  @override
  Future<PackState> state(AudioPack pack) async => PackState.installed;

  @override
  Future<void> download(AudioPack pack, {PackProgress? onProgress, bool Function()? cancelled}) async {}

  @override
  Future<void> remove(AudioPack pack) async {}

  Future<void> _fetch(String rel) => _pending[rel] ??= () async {
        try {
          final res = await web.window.fetch(_url(rel).toJS).toDart;
          if (res.ok) _bytes[rel] = (await res.arrayBuffer().toDart).toDart.asUint8List();
        } catch (_) {
          // الشبكة متقطعة: يُجلب المقطع عند تشغيله.
        } finally {
          _pending.remove(rel);
        }
      }();

  @override
  Future<void> prefetch(Iterable<String> relativePaths) async {
    final queue = [for (final r in relativePaths) if (!_bytes.containsKey(r)) r];
    var next = 0;
    Future<void> worker() async {
      while (next < queue.length) {
        await _fetch(queue[next++]);
      }
    }

    await Future.wait([for (var i = 0; i < _parallel; i++) worker()]);
  }

  @override
  Future<Source?> sourceFor(String relativePath) async {
    // إن كان قيد الجلب ننتظره بدل طلبه مرة ثانية.
    final waiting = _pending[relativePath];
    if (waiting != null) await waiting;
    final b = _bytes[relativePath];
    return b != null ? BytesSource(b, mimeType: 'audio/mpeg') : UrlSource(_url(relativePath));
  }
}
