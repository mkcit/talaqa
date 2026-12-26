import 'dart:typed_data';

import 'clip_element_stub.dart' if (dart.library.js_interop) 'clip_element_web.dart';

/// عنصر صوت واحد يُعاد استعماله في المتصفح.
///
/// سفاري على الآيفون لا يشغّل صوتاً إلا بلمسة، ولكل عنصر صوت على حدة. في ألعاب الأطفال تتتابع
/// المقاطع وحدها (الكلمة ثم التشجيع ثم السؤال التالي)، فنفتح العنصر بأول لمسة ثم نبدّل مصدره.
abstract interface class ClipElement {
  /// يُستدعى داخل معالج اللمسة مباشرة. لا يفعل شيئاً بعد أول نجاح.
  void unlock();

  /// يكتمل عند نهاية المقطع أو إيقافه. يعيد false إن رفض المتصفح تشغيله.
  Future<bool> play({Uint8List? bytes, String? url, String mimeType, double rate});
  void stop();
}

/// null خارج المتصفح: هناك مشغّل الصوت المعتاد يكفي.
final ClipElement? clipElement = createClipElement();
