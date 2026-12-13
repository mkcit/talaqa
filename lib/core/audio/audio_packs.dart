import 'package:audioplayers/audioplayers.dart';

import 'audio_config.dart';
import 'audio_packs_stub.dart'
    if (dart.library.io) 'audio_packs_io.dart'
    if (dart.library.js_interop) 'audio_packs_web.dart';
import 'speech_manifest.dart';

enum PackState { installed, outdated, missing }

/// تقدّم التنزيل: ما وصل من البايتات، والمجموع إن عُرف.
typedef PackProgress = void Function(int received, int? total);

/// مصدر المقاطع الجاهزة. يشبه مجلد الملفات المشتركة في موقع ASP.NET:
/// على الويب تُقرأ من الموقع نفسه عند الحاجة، وفي التطبيق المثبّت تُنزَّل حزمة المرحلة
/// مرة واحدة ثم تعمل دون إنترنت.
abstract class AudioPackStore {
  /// على الويب كل مقطع يُجلب عند تشغيله، فلا حاجة إلى تنزيل حزم.
  bool get streams;

  Future<PackState> state(AudioPack pack);

  /// ينزّل حزمة المرحلة ويفكّها مكان القديمة. [cancelled] يُسأل أثناء التنزيل.
  Future<void> download(AudioPack pack, {PackProgress? onProgress, bool Function()? cancelled});

  Future<void> remove(AudioPack pack);

  /// يجلب مقاطع الوحدة مسبقاً حتى لا ينتظر المتعلم عند كل جملة (للويب؛ في التطبيق المثبّت هي محلية أصلاً).
  Future<void> prefetch(Iterable<String> relativePaths);

  /// المصدر القابل للتشغيل لملف من الفهرس، أو null إن لم يكن متاحاً بعد (فيُقرأ بصوت الجهاز).
  Future<Source?> sourceFor(String relativePath);
}

AudioPackStore createAudioPackStore(AudioConfig config) => createPlatformPackStore(config);

/// خطأ تنزيل مفهوم للمتعلم.
class PackDownloadException implements Exception {
  const PackDownloadException(this.cancelled);
  final bool cancelled;
}
