import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart' show AudioPlayer, BytesSource, UrlSource;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/audio/audio_services.dart' show Speaker;
import '../../core/audio/clip_element.dart';
import '../../core/audio/device_audio.dart' show ClipSpeaker;
import '../../core/db/event_log.dart';
import '../../core/providers.dart';

/// أنشطة شاشة الأطفال، بمفاتيحها في kids.config.json وفي سجل الأحداث.
enum KidsActivity { look, listen, read, spell, say }

abstract final class KidsEvents {
  /// جولة نشاط. completed=false إن خرج الطفل قبل نهايتها: يُحسب وقتها ولا تُعطي نجمة.
  static const round = 'kids_round';
}

class KidsWord {
  KidsWord.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      en = j['en'] as String,
      ar = j['ar'] as String,
      img = j['img'] as String,
      question = j['q'] as String?,
      short = j['short'] as String,
      long = j['long'] as String;

  final String id, en, ar;

  /// اسم الصورة، أو «n:3» لعدد من التفاحات.
  final String img;

  /// سؤال الصغار: Where is the cat?
  final String? question;
  final String short, long;

  String? sentence(String kind) => switch (kind) {
    'short' => short,
    'long' => long,
    _ => null,
  };
}

class KidsTheme {
  KidsTheme.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      ar = j['ar'] as String,
      img = j['img'] as String,
      colour = int.parse('FF${(j['colour'] as String).substring(1)}', radix: 16),
      little = j['little'] as bool,
      words = [for (final w in j['words'] as List) KidsWord.fromJson(w as Map<String, dynamic>)];

  final String id, ar, img;
  final int colour;

  /// يناسب الصغار: كلماته تُعرف من الصورة وحدها.
  final bool little;
  final List<KidsWord> words;
}

class KidsGroup {
  KidsGroup.fromJson(Map<String, dynamic> j)
    : activities = [for (final a in j['activities'] as List) KidsActivity.values.byName(a as String)],
      wordsPerRound = j['wordsPerRound'] as int,
      choices = j['choices'] as int,
      sentence = j['sentence'] as String,
      tileExtent = (j['tileExtent'] as num).toDouble();

  final List<KidsActivity> activities;
  final int wordsPerRound, choices;
  final String sentence;
  final double tileExtent;
}

typedef KidsContent = ({
  List<KidsTheme> themes,
  List<String> praise,
  String again,
  String done,
  Map<AgeGroup, KidsGroup> groups,
  double starAt,
  int exitHoldMs,
  int maxRoundSec,
});

final kidsContentProvider = FutureProvider<KidsContent>((ref) async {
  final read = ref.read(assetReaderProvider);
  final w = jsonDecode(await read('assets/kids/words.json')) as Map<String, dynamic>;
  final c = jsonDecode(await read('assets/config/kids.config.json')) as Map<String, dynamic>;
  return (
    themes: [for (final t in w['themes'] as List) KidsTheme.fromJson(t as Map<String, dynamic>)],
    praise: (w['praise'] as List).cast<String>(),
    again: w['again'] as String,
    done: w['done'] as String,
    groups: {
      for (final e in (c['groups'] as Map<String, dynamic>).entries)
        AgeGroup.values.byName(e.key): KidsGroup.fromJson(e.value as Map<String, dynamic>),
    },
    starAt: (c['starAt'] as num).toDouble(),
    exitHoldMs: c['exitHoldMs'] as int,
    maxRoundSec: (c['maxRoundMinutes'] as int) * 60,
  );
});

/// ما أنجزه الطفل، محسوباً من السجل: نجمة لكل نشاط في كل موضوع، وتاريخ كل كلمة.
class KidsProgress {
  const KidsProgress({this.stars = const {}, this.seen = const {}, this.missed = const {}});
  final Map<String, Set<KidsActivity>> stars;

  /// كم مرة ظهرت الكلمة، والكلمات التي أخطأ فيها آخر مرة.
  final Map<String, int> seen;
  final Set<String> missed;

  int get total => stars.values.fold(0, (a, s) => a + s.length);
}

KidsProgress kidsProgressFrom(Iterable<Map<String, dynamic>> rounds) {
  final stars = <String, Set<KidsActivity>>{};
  final seen = <String, int>{};
  final missed = <String>{};
  for (final r in rounds) {
    final activity = KidsActivity.values.asNameMap()[r['activity']];
    if (r['star'] == true && activity != null) (stars[r['themeId'] as String] ??= {}).add(activity);
    final wrong = {...((r['missed'] as List?) ?? const []).cast<String>()};
    for (final id in ((r['words'] as List?) ?? const []).cast<String>()) {
      seen[id] = (seen[id] ?? 0) + 1;
      // «صور وكلمات» لا سؤال فيها، فلا تمحو خطأً سابقاً.
      if (activity != KidsActivity.look) wrong.contains(id) ? missed.add(id) : missed.remove(id);
    }
  }
  return KidsProgress(stars: stars, seen: seen, missed: missed);
}

final kidsProgressProvider = FutureProvider<KidsProgress>((ref) async {
  final db = ref.watch(databaseProvider);
  final learner = await ref.watch(learnerIdProvider.future);
  final rows =
      await (db.select(db.events)
            ..where((e) => e.learnerId.equals(learner) & e.type.equals(KidsEvents.round))
            ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
          .get();
  return kidsProgressFrom([for (final r in rows) jsonDecode(r.payload) as Map<String, dynamic>]);
});

/// كلمات الجولة: ما أخطأ فيه أولاً، ثم الأقل ظهوراً، فتدور الجولات على كلمات الموضوع كلها.
List<KidsWord> pickWords(List<KidsWord> words, int n, KidsProgress p) {
  int rank(KidsWord w) => p.missed.contains(w.id) ? -1 : (p.seen[w.id] ?? 0);
  final sorted = [...words.indexed]
    ..sort((a, b) {
      final r = rank(a.$2).compareTo(rank(b.$2));
      return r != 0 ? r : a.$1.compareTo(b.$1);
    });
  return [for (final (_, w) in sorted.take(n)) w];
}

/// خيارات السؤال: الكلمة المطلوبة مع غيرها من الموضوع نفسه، بترتيب عشوائي.
List<KidsWord> choicesFor(KidsWord target, List<KidsWord> pool, int n, Random random) {
  final others = [
    for (final w in pool)
      if (w.id != target.id) w,
  ]..shuffle(random);
  return [target, ...others.take(n - 1)]..shuffle(random);
}

/// صوت شاشة الأطفال: مقاطع «Kids» الجاهزة، وإلا صوت الجهاز. الخطأ في الصوت لا يوقف اللعب.
class KidsVoice {
  KidsVoice(this.audio);
  final AudioDeps? audio;

  static const speaker = 'Kids';

  /// أطول انتظار لمقطع: إن علق المشغّل أكملت اللعبة دونه.
  static const _maxWait = Duration(seconds: 8);

  AudioPlayer? _player;

  /// يُستدعى مع كل لمسة، ليسمح المتصفح بالأصوات التي تأتي بعدها وحدها.
  void unlock() => clipElement?.unlock();

  Future<void> say(String text) async {
    final s = audio?.speaker;
    if (s == null) return;
    try {
      await _say(s, text).timeout(_maxWait);
    } catch (e) {
      debugPrint('kids voice: $e');
    }
  }

  Future<void> _say(Speaker s, String text) async {
    if (s is! ClipSpeaker) return s.speak(text);
    final file = s.manifest.fileFor(text, speaker: speaker);
    final el = clipElement;
    if (el != null && file != null) {
      switch (await s.packs.sourceFor(file)) {
        case BytesSource(:final bytes):
          await el.play(bytes: bytes, rate: s.rate.value);
          return;
        case UrlSource(:final url):
          await el.play(url: url, rate: s.rate.value);
          return;
        default:
      }
    }
    await s.speak(text, speaker: speaker);
  }

  /// يشغّل تسجيل الطفل نفسه.
  Future<void> playWav(Uint8List wav) async {
    await stop();
    try {
      if (clipElement case final el?) {
        await el.play(bytes: wav, mimeType: 'audio/wav');
      } else {
        await (_player ??= AudioPlayer()).play(BytesSource(wav, mimeType: 'audio/wav'));
      }
    } catch (e) {
      debugPrint('kids voice: $e');
    }
  }

  Future<void> stop() async {
    try {
      clipElement?.stop();
      await _player?.stop();
      await audio?.speaker.stop();
    } catch (_) {}
  }

  /// يجلب مقاطع الموضوع مسبقاً (على الويب)، فلا ينتظر الطفل بعد اللمس.
  Future<void> prefetch(Iterable<String> texts) async {
    if (audio?.speaker case final ClipSpeaker s) {
      try {
        await s.packs.prefetch([for (final t in texts) ?s.manifest.fileFor(t, speaker: speaker)]);
      } catch (_) {}
    }
  }
}

final kidsVoiceProvider = Provider<KidsVoice>((ref) => KidsVoice(ref.watch(audioDepsProvider).value));

/// يسجّل جولة نشاط واحدة.
Future<void> logKidsRound(
  EventLog log, {
  required String learnerId,
  required String themeId,
  required KidsActivity activity,
  required List<KidsWord> words,
  required Set<String> missed,
  required bool completed,
  required bool star,
  required int elapsedSec,
}) => log.append(
  learnerId: learnerId,
  type: KidsEvents.round,
  payload: {
    'themeId': themeId,
    'activity': activity.name,
    'words': [for (final w in words) w.id],
    'missed': [...missed],
    'completed': completed,
    'star': star,
    'elapsedSec': elapsedSec,
  },
);
