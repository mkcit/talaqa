import 'dart:typed_data';

/// ما خرج من محاولة نطق واحدة.
class Take {
  const Take({required this.durationSec, this.wav, this.transcript, this.firstWordSec, required this.engine});

  final double durationSec;

  /// فارغ إن لم يُتَح الميكروفون للتسجيل (والتعرّف قد يكون عمل).
  final Uint8List? wav;

  /// فارغ إن لم يتوفر محرك تعرّف على هذا الجهاز.
  final String? transcript;

  /// الثواني من بدء الاستماع حتى أول كلمة مسموعة: زمن الاستجابة.
  final double? firstWordSec;

  /// web_speech أو whisper أو none.
  final String engine;

  bool get heardSomething => (transcript ?? '').trim().isNotEmpty;
}

/// القراءة بصوت آلي (Piper لاحقاً، صوت الجهاز الآن).
abstract interface class Speaker {
  Future<void> speak(String text, {bool slow = false});
  Future<void> stop();
}

/// تسجيل الميكروفون كعيّنات PCM.
abstract interface class Recorder {
  Future<bool> hasPermission();
  Future<void> start();

  /// يعيد عيّنات PCM ذات 16 بت (بلا ترويسة).
  Future<Uint8List> stop();
  Future<void> cancel();
}

/// تحويل الكلام إلى نص.
abstract interface class Recognizer {
  bool get available;
  String get engine;
  Future<void> start({required String lang, void Function(String partial)? onPartial});
  Future<({String text, double? firstWordSec})> stop({required Duration grace});
  Future<void> cancel();
}

/// حين لا يوجد محرك تعرّف على المنصة: يبقى التقييم الذاتي متاحاً.
class NoRecognizer implements Recognizer {
  const NoRecognizer();
  @override
  bool get available => false;
  @override
  String get engine => 'none';
  @override
  Future<void> start({required String lang, void Function(String partial)? onPartial}) async {}
  @override
  Future<({String text, double? firstWordSec})> stop({required Duration grace}) async => (text: '', firstWordSec: null);
  @override
  Future<void> cancel() async {}
}
