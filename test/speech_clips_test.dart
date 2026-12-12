import 'dart:convert';
import 'dart:io';

import 'package:curriculum/curriculum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:session_engine/session_engine.dart';
import 'package:talaqa/core/audio/speech_manifest.dart';
import 'package:talaqa/core/audio/voice_choice.dart';

import 'support/fake_audio.dart';

void main() {
  group('اختيار صوت الجهاز', () {
    // قائمة تشبه ما يعطيه Safari على آيفون لغته عربية.
    const iphone = <DeviceVoice>[
      (name: 'Maged', locale: 'ar-SA'),
      (name: 'Albert', locale: 'en-US'),
      (name: 'Bad News', locale: 'en-US'),
      (name: 'Fred', locale: 'en-US'),
      (name: 'Daniel', locale: 'en-GB'),
      (name: 'Samantha', locale: 'en-US'),
      (name: 'Zarvox', locale: 'en-US'),
    ];
    DeviceVoice? pick(List<DeviceVoice> v) =>
        pickVoice(v, hints: audioConfig.voiceHints, excluded: audioConfig.excludedVoices);

    test('يتجاوز الأصوات الهزلية والعربية ويأخذ Samantha', () {
      expect(pick(iphone)?.name, 'Samantha');
    });
    test('الصوت المحسَّن يتقدّم على العادي', () {
      expect(pick([...iphone, (name: 'Ava (Premium)', locale: 'en-US')])?.name, 'Ava (Premium)');
    });
    test('بلا تلميح مطابق: الأمريكي قبل البريطاني', () {
      expect(pick(const [(name: 'Xyz', locale: 'en_GB'), (name: 'Abc', locale: 'en-US')])?.name, 'Abc');
    });
    test('لا إنجليزي إلا الهزلي: لا اختيار (يبقى إعداد اللغة)', () {
      expect(pick(const [(name: 'Albert', locale: 'en-US'), (name: 'Maged', locale: 'ar-SA')]), isNull);
      expect(pick(const []), isNull);
    });
  });

  group('المقاطع الجاهزة', () {
    final manifest = SpeechManifest.fromJson(
        jsonDecode(File('assets/audio/manifest.json').readAsStringSync()) as Map<String, dynamic>);

    test('كل ما في فهرس الوحدة له ملف موجود', () {
      for (final f in Directory('assets/content').listSync(recursive: true).whereType<File>()) {
        if (!f.path.contains('unit_')) continue;
        final unit = Unit.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
        for (final item in speechCatalog(unit)) {
          final clips = manifest.items[item.key];
          expect(clips, isNotNull, reason: 'لا مقطع لـ ${item.key}؛ أعد تشغيل tool/tts/generate_audio.py');
          for (final f in [clips!.normal, clips.slow]) {
            expect(File('assets/audio/$f').existsSync(), isTrue, reason: f);
          }
        }
        // ما يطلبه التطبيق فعلاً: جمل المحاكاة بلا متكلم، والنص الكامل.
        for (final t in unit.inputTexts) {
          for (final s in transcriptSegments(t.transcript)) {
            expect(manifest.fileFor(s), isNotNull, reason: s);
          }
          expect(manifest.fileFor(fullTextOf(t.transcript)), isNotNull);
        }
      }
    });

    test('كل مجلد صوت مسجّل في pubspec (Flutter لا يقرأ المجلدات الفرعية وحده)', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final d in Directory('assets/audio').listSync().whereType<Directory>()) {
        final rel = d.path.replaceAll(r'\', '/');
        expect(pubspec, contains('- $rel/'), reason: rel);
      }
    });

    test('سرعة كل مقطع قريبة من هدف مرحلته، والبطيء أبطأ', () {
      final profiles = jsonDecode(File('assets/config/speech.profiles.json').readAsStringSync()) as Map<String, dynamic>;
      final tolerance = (profiles['tolerancePct'] as num) / 100;
      final stages = profiles['stages'] as Map<String, dynamic>;
      expect(stages.keys, ['A1', 'A2.1', 'A2.2', 'B1.1', 'B1.2', 'B2.1', 'B2.2', 'C1'],
          reason: 'مراحل التقييم نفسها في assessment.config.json');
      num? prev;
      for (final p in stages.values) {
        final wpm = (p as Map)['wpm'] as num;
        expect(p['slowWpm'] as num, lessThan(wpm));
        if (prev != null) expect(wpm, greaterThan(prev), reason: 'كل مرحلة أسرع مما قبلها');
        prev = wpm;
      }
      expect(manifest.measuredWpm, isNotEmpty);
      for (final MapEntry(:key, :value) in manifest.measuredWpm.entries) {
        final target = stages[value.stage] as Map;
        expect((value.normal - (target['wpm'] as num)).abs() / (target['wpm'] as num), lessThanOrEqualTo(tolerance),
            reason: '$key: ${value.normal} wpm');
        expect((value.slow - (target['slowWpm'] as num)).abs() / (target['slowWpm'] as num), lessThanOrEqualTo(tolerance),
            reason: '$key (ببطء): ${value.slow} wpm');
      }
    });

    test('البحث: بالمتكلم ثم بدونه، والنسخة البطيئة، والمفقود null', () {
      const m = SpeechManifest(engine: 'x', items: {
        'Lina|Hi.': (normal: 'a.mp3', slow: 'a-s.mp3'),
        'Hi.': (normal: 'b.mp3', slow: 'b-s.mp3'),
      });
      expect(m.fileFor('Hi.', speaker: 'Lina'), 'a.mp3');
      expect(m.fileFor('Hi.', speaker: 'Lina', slow: true), 'a-s.mp3');
      expect(m.fileFor(' Hi. ', speaker: 'Sami'), 'b.mp3');
      expect(m.fileFor('Bye.'), isNull);
      expect(SpeechManifest.empty.fileFor('Hi.'), isNull);
      expect(() => SpeechManifest.fromJson({'items': {}}), throwsFormatException);
    });
  });
}
