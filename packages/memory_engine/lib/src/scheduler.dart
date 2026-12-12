import 'package:fsrs/fsrs.dart' as fsrs;

import 'cards.dart';
import 'config.dart';

/// تقييم المتعلم لنفسه بأربع درجات.
enum Rating {
  again(1, 'نسيت'),
  hard(2, 'صعب'),
  good(3, 'جيد'),
  easy(4, 'سهل');

  const Rating(this.value, this.labelAr);
  final int value;
  final String labelAr;

  static Rating fromValue(int v) =>
      values.firstWhere((r) => r.value == v, orElse: () => throw ArgumentError.value(v, 'rating'));

  fsrs.Rating get _fsrs => fsrs.Rating.fromValue(value);
}

/// سجل مراجعة واحدة (ReviewLog في الوثيقة).
class ReviewRecord {
  const ReviewRecord({
    required this.cardId,
    required this.rating,
    required this.reviewedAt,
    required this.durationMs,
    this.wasNew = false,
  });

  final String cardId;
  final Rating rating;
  final DateTime reviewedAt;
  final int? durationMs;

  /// أول مراجعة للبطاقة: تُحسب من حد البطاقات الجديدة اليومي.
  final bool wasNew;

  Map<String, dynamic> toJson() => {
        'cardId': cardId,
        'rating': rating.value,
        'reviewedAt': reviewedAt.toIso8601String(),
        'durationMs': durationMs,
        'wasNew': wasNew,
      };

  factory ReviewRecord.fromJson(Map<String, dynamic> j) => ReviewRecord(
        cardId: j['cardId'] as String,
        rating: Rating.fromValue(j['rating'] as int),
        reviewedAt: DateTime.parse(j['reviewedAt'] as String),
        durationMs: j['durationMs'] as int?,
        wasNew: j['wasNew'] as bool? ?? false,
      );
}

/// غلاف حول FSRS بإعدادات الملف، يعمل على [StudyCard] ولا يغيّر الأصل.
class MemoryScheduler {
  MemoryScheduler(this.config, {bool? fuzz})
      : _scheduler = _build(config, fuzz ?? config.enableFuzzing),
        _preview = _build(config, false);

  final MemoryConfig config;
  final fsrs.Scheduler _scheduler;

  /// للمعاينة على الأزرار: بلا عشوائية، حتى لا يختلف الرقم المعروض عن نفسه.
  final fsrs.Scheduler _preview;

  static fsrs.Scheduler _build(MemoryConfig c, bool fuzz) {
    return fsrs.Scheduler(
      desiredRetention: c.desiredRetention,
      learningSteps: c.learningSteps,
      relearningSteps: c.relearningSteps,
      maximumInterval: c.maximumIntervalDays,
      enableFuzzing: fuzz,
    );
  }

  static fsrs.Card _copy(fsrs.Card c) => fsrsFromJson(c.toMap());

  ({StudyCard card, ReviewRecord log}) review(StudyCard card, Rating rating, {required DateTime at, int? durationMs}) {
    final r = _scheduler.reviewCard(_copy(card.fsrsCard), rating._fsrs, reviewDateTime: at.toUtc());
    return (
      card: card.withFsrs(r.card),
      log: ReviewRecord(cardId: card.id, rating: rating, reviewedAt: at.toUtc(), durationMs: durationMs, wasNew: card.isNew),
    );
  }

  /// متى تعود البطاقة بعد كل تقييم، للعرض تحت الأزرار.
  Map<Rating, Duration> preview(StudyCard card, {required DateTime at}) => {
        for (final r in Rating.values)
          r: _preview.reviewCard(_copy(card.fsrsCard), r._fsrs, reviewDateTime: at.toUtc()).card.due.difference(at.toUtc()),
      };

  /// "راسخة": فاصل مراجعتها الحالي 21 يوماً فأكثر.
  bool isMature(StudyCard card) {
    final last = card.fsrsCard.lastReview;
    if (last == null) return false;
    return card.due.difference(last).inDays >= config.matureIntervalDays;
  }
}

/// يقترح تقييماً من نطق المتعلم: نسبة كلمات العبارة التي سُمعت، وكم ثانية
/// مرّت قبل أول كلمة. المتعلم يستطيع تغيير الاقتراح دائماً.
Rating suggestRating({required double matchRatio, required double latencySec, required VoiceRatingConfig config}) {
  if (matchRatio >= config.fullMatchRatio) {
    if (latencySec <= config.easyWithinSec) return Rating.easy;
    if (latencySec <= config.goodWithinSec) return Rating.good;
    return Rating.hard;
  }
  if (matchRatio >= config.partialMatchRatio) return Rating.hard;
  return Rating.again;
}
