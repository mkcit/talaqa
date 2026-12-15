import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'web_env.dart';

PlatformEnv createPlatformEnv() => _IoEnv();

class _IoEnv implements PlatformEnv {
  @override
  bool get isInstalled => true;

  @override
  Future<bool> keepDataPersistent() async => true;

  @override
  Future<bool> saveFile(Uint8List bytes, {required String fileName, required String mimeType}) async {
    // نافذة الحفظ تكتب الملف بنفسها، وتُرجع null إن ألغى المتعلم.
    return await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType) != null;
  }

  @override
  Future<Uint8List?> pickFile({required List<String> extensions}) async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: extensions);
    return f?.readAsBytes();
  }

  @override
  bool restart() => false;
}
