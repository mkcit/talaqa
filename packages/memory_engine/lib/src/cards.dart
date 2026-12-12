import 'package:curriculum/curriculum.dart';
import 'package:fsrs/fsrs.dart' as fsrs;

/// أنواع البطاقات الأربعة (FR-22).
enum CardType {
  /// ترى العبارة الإنجليزية وتتذكر معناها.
  recognize('recognize', 'تعرّف'),

  /// ترى المعنى العربي وتقول العبارة بصوت عالٍ. النوع الأساسي.
  produce('produce', 'إنتاج'),

  /// تكمل الفراغ في جملة.
  cloze('cloze', 'إكمال'),

  /// تصحح خطأً وقعتَ فيه أنت.
  fix('fix', 'تصحيح خطأ');

  const CardType(this.key, this.labelAr);
  final String key;
  final String labelAr;

  static CardType fromKey(String key) =>
      values.firstWhere((t) => t.key == key, orElse: () => throw ArgumentError.value(key, 'key'));
}

/// من أين جاءت البطاقة.
enum CardSource {
  chunk('chunk'),
  personal('personal'),
  error('error');

  const CardSource(this.key);
  final String key;

  static CardSource fromKey(String key) =>
      values.firstWhere((t) => t.key == key, orElse: () => throw ArgumentError.value(key, 'key'));
}

/// بطاقة مراجعة. نصوصها محفوظة فيها عند إنشائها، فتُعرض دون الرجوع للمنهج،
/// وحالة FSRS بداخلها كما في الوثيقة.
class StudyCard {
  const StudyCard({
    required this.id,
    required this.type,
    required this.sourceType,
    required this.sourceId,
    required this.unitId,
    required this.createdAt,
    required this.fsrsCard,
    this.promptAr,
    this.promptEn,
    this.answerEn,
    this.answerAr,
    this.hintEn,
  });

  /// "<المصدر>#<النوع>"، فإنشاء البطاقة نفسها مرتين لا يكررها.
  final String id;
  final CardType type;
  final CardSource sourceType;
  final String sourceId;
  final String unitId;
  final DateTime createdAt;
  final fsrs.Card fsrsCard;

  final String? promptAr;
  final String? promptEn;
  final String? answerEn;
  final String? answerAr;

  /// الجملة الشخصية (أو مثال العبارة) بفراغ مكان العبارة، تظهر كتلميح.
  final String? hintEn;

  /// لم تُراجَع قط.
  bool get isNew => fsrsCard.lastReview == null;
  DateTime get due => fsrsCard.due;

  StudyCard withFsrs(fsrs.Card c) => StudyCard(
        id: id,
        type: type,
        sourceType: sourceType,
        sourceId: sourceId,
        unitId: unitId,
        createdAt: createdAt,
        fsrsCard: c,
        promptAr: promptAr,
        promptEn: promptEn,
        answerEn: answerEn,
        answerAr: answerAr,
        hintEn: hintEn,
      );

  StudyCard withDue(DateTime due) => withFsrs(fsrs.Card.fromMap({...fsrsCard.toMap(), 'due': due.toIso8601String()}));

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.key,
        'sourceType': sourceType.key,
        'sourceId': sourceId,
        'unitId': unitId,
        'createdAt': createdAt.toIso8601String(),
        'fsrs': fsrsCard.toMap(),
        'promptAr': promptAr,
        'promptEn': promptEn,
        'answerEn': answerEn,
        'answerAr': answerAr,
        'hintEn': hintEn,
      };

  factory StudyCard.fromJson(Map<String, dynamic> j) => StudyCard(
        id: j['id'] as String,
        type: CardType.fromKey(j['type'] as String),
        sourceType: CardSource.fromKey(j['sourceType'] as String),
        sourceId: j['sourceId'] as String,
        unitId: j['unitId'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        fsrsCard: fsrsFromJson(j['fsrs'] as Map<String, dynamic>),
        promptAr: j['promptAr'] as String?,
        promptEn: j['promptEn'] as String?,
        answerEn: j['answerEn'] as String?,
        answerAr: j['answerAr'] as String?,
        hintEn: j['hintEn'] as String?,
      );
}

/// يقرأ حالة FSRS من JSON، مع تحويل الأرقام الصحيحة إلى عشرية (3 ← 3.0).
fsrs.Card fsrsFromJson(Map<String, dynamic> m) => fsrs.Card.fromMap({
      ...m,
      'stability': (m['stability'] as num?)?.toDouble(),
      'difficulty': (m['difficulty'] as num?)?.toDouble(),
    });

/// معرّف رقمي ثابت لبطاقة FSRS، مشتق من المعرّف النصي (FNV-1a بـ 32 بت).
int stableIntId(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

fsrs.Card _newFsrs(String id, DateTime now) => fsrs.Card(cardId: stableIntId(id), due: now);

final _ellipsis = RegExp(r'\.\.\.|…');
final _wordChar = RegExp(r"[A-Za-z0-9']");

/// يضع "_____" مكان الجزء الثابت من العبارة في الجملة، ككلمات كاملة ودون
/// اعتبار لحالة الأحرف. null إذا لم تظهر العبارة في الجملة.
String? blankChunk(String sentence, String chunkText) {
  final core = chunkText.split(_ellipsis).first.trim().replaceFirst(RegExp(r'[.!?,]+$'), '');
  if (core.isEmpty) return null;
  final lower = sentence.toLowerCase();
  final needle = core.toLowerCase();
  var from = 0;
  while (true) {
    final i = lower.indexOf(needle, from);
    if (i < 0) return null;
    final end = i + needle.length;
    final okStart = i == 0 || !_wordChar.hasMatch(sentence[i - 1]);
    final okEnd = end == sentence.length || !_wordChar.hasMatch(sentence[end]);
    if (okStart && okEnd) return '${sentence.substring(0, i)}_____${sentence.substring(end)}';
    from = i + 1;
  }
}

/// يعيد العبارة مكان "_____" بعد إظهار الإجابة (عكس [blankChunk]).
String fillBlank(String blanked, String chunkText) {
  final core = chunkText.split(_ellipsis).first.trim().replaceFirst(RegExp(r'[.!?,]+$'), '');
  return blanked.replaceFirst('_____', core);
}

/// عبارة لاحظها المتعلم في خطوة "الملاحظة": بطاقة إنتاج (من المعنى العربي)
/// وبطاقة إكمال من جملته الشخصية، أو من مثال العبارة إن لم تحوها جملته.
List<StudyCard> cardsForNoticedChunk(
  Chunk chunk, {
  required String unitId,
  required String? personalSentence,
  required DateTime now,
}) {
  final personal = personalSentence?.trim();
  final personalBlank = personal == null || personal.isEmpty ? null : blankChunk(personal, chunk.textEn);
  String? exampleBlank;
  String? exampleFull;
  for (final e in chunk.examples) {
    final b = blankChunk(e, chunk.textEn);
    if (b != null) {
      exampleBlank = b;
      exampleFull = e;
      break;
    }
  }
  final hasPersonal = personal != null && personal.isNotEmpty;

  final produceId = '${chunk.id}#${CardType.produce.key}';
  final cards = [
    StudyCard(
      id: produceId,
      type: CardType.produce,
      sourceType: hasPersonal ? CardSource.personal : CardSource.chunk,
      sourceId: chunk.id,
      unitId: unitId,
      createdAt: now,
      fsrsCard: _newFsrs(produceId, now),
      promptAr: chunk.meaningAr,
      answerEn: chunk.textEn,
      hintEn: personalBlank ?? (hasPersonal ? personal : exampleBlank),
    ),
  ];

  final clozePrompt = personalBlank ?? exampleBlank;
  if (clozePrompt != null) {
    final clozeId = '${chunk.id}#${CardType.cloze.key}';
    cards.add(StudyCard(
      id: clozeId,
      type: CardType.cloze,
      sourceType: personalBlank != null ? CardSource.personal : CardSource.chunk,
      sourceId: chunk.id,
      unitId: unitId,
      createdAt: now,
      fsrsCard: _newFsrs(clozeId, now),
      promptEn: clozePrompt,
      promptAr: chunk.meaningAr,
      answerEn: personalBlank != null ? personal : exampleFull,
    ));
  }
  return cards;
}

/// عبارة ضغطها المتعلم في النص ليضيفها: بطاقة تعرّف.
StudyCard cardForTappedChunk(Chunk chunk, {required String unitId, required DateTime now}) {
  final id = '${chunk.id}#${CardType.recognize.key}';
  return StudyCard(
    id: id,
    type: CardType.recognize,
    sourceType: CardSource.chunk,
    sourceId: chunk.id,
    unitId: unitId,
    createdAt: now,
    fsrsCard: _newFsrs(id, now),
    promptEn: chunk.textEn,
    answerAr: chunk.meaningAr,
    hintEn: chunk.examples.isEmpty ? null : chunk.examples.first,
  );
}

/// خطأ متكرر من محادثات المتعلم: بطاقة تصحيح (تُستعمل من الدفعة 4).
StudyCard cardForError({
  required String errorId,
  required String unitId,
  required String original,
  required String correction,
  required String explanationAr,
  required DateTime now,
}) {
  final id = '$errorId#${CardType.fix.key}';
  return StudyCard(
    id: id,
    type: CardType.fix,
    sourceType: CardSource.error,
    sourceId: errorId,
    unitId: unitId,
    createdAt: now,
    fsrsCard: _newFsrs(id, now),
    promptEn: original,
    answerEn: correction,
    answerAr: explanationAr,
  );
}
