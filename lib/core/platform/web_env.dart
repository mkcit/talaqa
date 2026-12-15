import 'dart:typed_data';

import 'web_env_stub.dart'
    if (dart.library.io) 'web_env_io.dart'
    if (dart.library.js_interop) 'web_env_web.dart';

/// ما يختلف بين نسخة الويب والتطبيق المثبّت في الملفات والتثبيت.
/// مثل صفحة أساسية مشتركة (Master Page) تخفي الفرق بين المتصفحات عن الصفحات.
abstract class PlatformEnv {
  /// نسخة الويب مثبّتة على الشاشة الرئيسية (أو تطبيق مثبّت أصلاً).
  bool get isInstalled;

  /// يطلب من المتصفح ألا يحذف بيانات التطبيق عند امتلاء المساحة أو عدم الاستعمال.
  Future<bool> keepDataPersistent();

  /// يحفظ ملفاً: على الجوال تظهر قائمة المشاركة (حفظ في الملفات، إرسال بالواتساب…)،
  /// وعلى الحاسوب يُنزَّل أو تظهر نافذة الحفظ. تُرجع false إن ألغى المتعلم.
  Future<bool> saveFile(Uint8List bytes, {required String fileName, required String mimeType});

  /// يفتح اختيار ملف ويرجع محتواه، أو null إن ألغى المتعلم.
  Future<Uint8List?> pickFile({required List<String> extensions});

  /// يعيد تشغيل التطبيق ليقرأ البيانات المستعادة. false إن لم يكن ممكناً (فيُطلب من المتعلم إعادة فتحه).
  bool restart();
}

final PlatformEnv platformEnv = createPlatformEnv();
