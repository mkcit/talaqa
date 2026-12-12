import 'package:audioplayers/audioplayers.dart';

import 'audio_config.dart';
import 'audio_packs.dart';
import 'speech_manifest.dart';

AudioPackStore createPlatformPackStore(AudioConfig config) => _WebPackStore(config);

/// على الويب تُنشر المقاطع ملفاتٍ عادية بجانب الصفحة، والمتصفح يجلب كل مقطع ويخزّنه.
class _WebPackStore implements AudioPackStore {
  _WebPackStore(this.config);
  final AudioConfig config;

  @override
  bool get streams => true;

  @override
  Future<PackState> state(AudioPack pack) async => PackState.installed;

  @override
  Future<void> download(AudioPack pack, {PackProgress? onProgress, bool Function()? cancelled}) async {}

  @override
  Future<void> remove(AudioPack pack) async {}

  // نسبةً إلى الصفحة، فيعمل على أي عنوان تُنشر عليه.
  @override
  Future<Source?> sourceFor(String relativePath) async =>
      UrlSource(Uri.base.resolve('${config.clipsDir}$relativePath').toString());
}
