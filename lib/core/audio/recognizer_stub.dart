import 'audio_services.dart';

/// على الجوال وسطح المكتب: محرك whisper.cpp يأتي في دفعة لاحقة.
Recognizer createPlatformRecognizer() => const NoRecognizer();
