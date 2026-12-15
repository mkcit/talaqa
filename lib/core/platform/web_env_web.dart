import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'web_env.dart';

PlatformEnv createPlatformEnv() => _WebEnv();

class _WebEnv implements PlatformEnv {
  @override
  bool get isInstalled =>
      web.window.matchMedia('(display-mode: standalone)').matches ||
      // سفاري على الآيفون يعلن التثبيت بهذه الخاصية.
      ((web.window.navigator as JSObject)['standalone'] as JSBoolean?)?.toDart == true;

  @override
  Future<bool> keepDataPersistent() async {
    try {
      return (await web.window.navigator.storage.persist().toDart).toDart;
    } catch (_) {
      return false;
    }
  }

  bool get _mobile => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> saveFile(Uint8List bytes, {required String fileName, required String mimeType}) async {
    final file = web.File([bytes.toJS].toJS, fileName, web.FilePropertyBag(type: mimeType));
    // على الآيفون: قائمة المشاركة تعمل داخل التطبيق المثبّت، أما التنزيل المباشر فلا يعمل فيه دائماً.
    if (_mobile) {
      final data = web.ShareData(files: [file].toJS);
      if (web.window.navigator.canShare(data)) {
        try {
          await web.window.navigator.share(data).toDart;
          return true;
        } catch (e) {
          // ألغى المتعلم المشاركة.
          return false;
        }
      }
    }
    final url = web.URL.createObjectURL(file);
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body!.append(a);
    a.click();
    a.remove();
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
    return true;
  }

  @override
  Future<Uint8List?> pickFile({required List<String> extensions}) async {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = extensions.map((e) => '.$e').join(',');
    final done = Completer<Uint8List?>();
    input.addEventListener(
        'change',
        (web.Event _) {
          final f = input.files?.item(0);
          if (f == null) {
            if (!done.isCompleted) done.complete(null);
            return;
          }
          f.arrayBuffer().toDart.then((b) {
            if (!done.isCompleted) done.complete(b.toDart.asUint8List());
          });
        }.toJS);
    input.addEventListener('cancel', (web.Event _) {
      if (!done.isCompleted) done.complete(null);
    }.toJS);
    input.click();
    return done.future;
  }

  @override
  bool restart() {
    web.window.location.reload();
    return true;
  }
}
