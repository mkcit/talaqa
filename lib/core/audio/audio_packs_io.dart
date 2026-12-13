import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'audio_config.dart';
import 'audio_packs.dart';
import 'speech_manifest.dart';

AudioPackStore createPlatformPackStore(AudioConfig config) => _IoPackStore(config);

/// في التطبيق المثبّت: حزمة لكل مرحلة تُنزَّل من الموقع وتُفك في مجلد دعم التطبيق.
/// ملف «<المرحلة>.version» بجانبها يحفظ نسخة الحزمة المنزّلة.
class _IoPackStore implements AudioPackStore {
  _IoPackStore(this.config);
  final AudioConfig config;
  Directory? _root;

  Future<Directory> _dir() async =>
      _root ??= await Directory(p.join((await getApplicationSupportDirectory()).path, 'audio')).create(recursive: true);

  File _marker(Directory root, AudioPack pack) => File(p.join(root.path, '${pack.stageId}.version'));

  @override
  bool get streams => false;

  @override
  Future<PackState> state(AudioPack pack) async {
    final m = _marker(await _dir(), pack);
    if (!await m.exists()) return PackState.missing;
    return (await m.readAsString()).trim() == pack.version ? PackState.installed : PackState.outdated;
  }

  @override
  Future<void> download(AudioPack pack, {PackProgress? onProgress, bool Function()? cancelled}) async {
    final root = await _dir();
    final zip = File(p.join(root.path, '${pack.stageId}.zip.part'));
    final client = HttpClient();
    try {
      final url = Uri.parse(config.remoteBaseUrl).resolve('${config.packsDir}${pack.stageId}.zip');
      final res = await (await client.getUrl(url)).close();
      if (res.statusCode != HttpStatus.ok) throw HttpException('HTTP ${res.statusCode}', uri: url);
      final total = res.contentLength > 0 ? res.contentLength : null;
      final sink = zip.openWrite();
      var got = 0;
      try {
        await for (final chunk in res) {
          if (cancelled?.call() ?? false) throw const PackDownloadException(true);
          sink.add(chunk);
          got += chunk.length;
          onProgress?.call(got, total);
        }
      } finally {
        await sink.close();
      }
      // الحزمة القديمة تُحذف قبل فك الجديدة حتى لا تبقى ملفات لم تعد مستعملة.
      await _removeFiles(root, pack);
      final zipPath = zip.path, dest = root.path;
      await Isolate.run(() => extractFileToDisk(zipPath, dest));
      await _marker(root, pack).writeAsString(pack.version);
    } finally {
      client.close(force: true);
      if (await zip.exists()) await zip.delete();
    }
  }

  Future<void> _removeFiles(Directory root, AudioPack pack) async {
    await for (final e in root.list()) {
      if (e is Directory && p.basename(e.path).startsWith('${pack.stageId}.u')) await e.delete(recursive: true);
    }
  }

  @override
  Future<void> remove(AudioPack pack) async {
    final root = await _dir();
    await _removeFiles(root, pack);
    final m = _marker(root, pack);
    if (await m.exists()) await m.delete();
  }

  @override
  Future<void> prefetch(Iterable<String> relativePaths) async {}

  @override
  Future<Source?> sourceFor(String relativePath) async {
    final f = File(p.join((await _dir()).path, relativePath));
    return await f.exists() ? DeviceFileSource(f.path) : null;
  }
}
