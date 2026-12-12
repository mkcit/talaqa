import 'dart:typed_data';

/// يلفّ عيّنات PCM ذات 16 بت بترويسة WAV حتى تُشغَّل وتُصدَّر كملف عادي.
Uint8List pcm16ToWav(Uint8List pcm, {required int sampleRate, int channels = 1}) {
  const bits = 16;
  final byteRate = sampleRate * channels * bits ~/ 8;
  final header = ByteData(44)
    ..setUint32(0, 0x52494646) // RIFF
    ..setUint32(4, 36 + pcm.length, Endian.little)
    ..setUint32(8, 0x57415645) // WAVE
    ..setUint32(12, 0x666d7420) // fmt
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, channels, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, byteRate, Endian.little)
    ..setUint16(32, channels * bits ~/ 8, Endian.little)
    ..setUint16(34, bits, Endian.little)
    ..setUint32(36, 0x64617461) // data
    ..setUint32(40, pcm.length, Endian.little);
  return Uint8List(44 + pcm.length)
    ..setAll(0, header.buffer.asUint8List())
    ..setAll(44, pcm);
}

/// مدة PCM ذات 16 بت بالثواني.
double pcm16Seconds(int byteLength, {required int sampleRate, int channels = 1}) =>
    byteLength / (sampleRate * channels * 2);
