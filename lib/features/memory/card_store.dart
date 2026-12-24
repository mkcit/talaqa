import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:memory_engine/memory_engine.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/database.dart';
import '../../core/db/event_log.dart';

abstract final class CardEvents {
  static const created = 'card_created';
  static const reviewed = 'card_reviewed';
}

/// حفظ البطاقات ومراجعاتها. الواجهة لا تعرف كيف يُحفظ، فتُختبر بنسخة وهمية.
abstract interface class CardStore {
  Future<List<StudyCard>> allCards();

  /// يضيف البطاقات غير الموجودة فقط، ويعيد عدد ما أضيف.
  Future<int> addCards(List<StudyCard> cards);
  Future<void> saveReview(StudyCard updated, ReviewRecord log);
  Future<List<ReviewRecord>> reviewLogs();
}

class DriftCardStore implements CardStore {
  DriftCardStore(this._db, this._log, this._learnerId, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final EventLog _log;
  final String _learnerId;
  final Uuid _uuid;

  /// معرّف البطاقة مأخوذ من العبارة فيتكرر بين أفراد الأسرة؛ في القاعدة يُسبق بمعرّف المتعلم.
  String _dbId(String cardId) => '$_learnerId:$cardId';
  String _cardId(String dbId) => dbId.startsWith('$_learnerId:') ? dbId.substring(_learnerId.length + 1) : dbId;

  @override
  Future<List<StudyCard>> allCards() async {
    final rows = await (_db.select(_db.cards)..where((c) => c.learnerId.equals(_learnerId))).get();
    return [for (final r in rows) StudyCard.fromJson(jsonDecode(r.data) as Map<String, dynamic>)];
  }

  @override
  Future<int> addCards(List<StudyCard> cards) => _db.transaction(() async {
    var added = 0;
    for (final c in cards) {
      final exists = await (_db.select(_db.cards)..where((r) => r.id.equals(_dbId(c.id)))).getSingleOrNull();
      if (exists != null) continue;
      await _db
          .into(_db.cards)
          .insert(
            CardsCompanion.insert(
              id: _dbId(c.id),
              learnerId: _learnerId,
              type: c.type.key,
              sourceType: c.sourceType.key,
              sourceId: c.sourceId,
              unitId: c.unitId,
              data: jsonEncode(c.toJson()),
              due: c.due,
              isNew: c.isNew,
              createdAt: c.createdAt,
              updatedAt: c.createdAt,
            ),
          );
      await _log.append(
        learnerId: _learnerId,
        type: CardEvents.created,
        payload: {'cardId': c.id, 'type': c.type.key, 'sourceType': c.sourceType.key, 'sourceId': c.sourceId},
      );
      added++;
    }
    return added;
  });

  @override
  Future<void> saveReview(StudyCard updated, ReviewRecord log) => _db.transaction(() async {
    await (_db.update(_db.cards)..where((c) => c.id.equals(_dbId(updated.id)))).write(
      CardsCompanion(
        data: Value(jsonEncode(updated.toJson())),
        due: Value(updated.due),
        isNew: Value(updated.isNew),
        updatedAt: Value(log.reviewedAt),
      ),
    );
    await _db
        .into(_db.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            id: _uuid.v4(),
            cardId: _dbId(log.cardId),
            rating: log.rating.value,
            reviewedAt: log.reviewedAt,
            durationMs: Value(log.durationMs),
            wasNew: log.wasNew,
          ),
        );
    await _log.append(learnerId: _learnerId, type: CardEvents.reviewed, payload: log.toJson());
  });

  @override
  Future<List<ReviewRecord>> reviewLogs() async {
    final rows = await (_db.select(_db.reviewLogs).join([
      innerJoin(_db.cards, _db.cards.id.equalsExp(_db.reviewLogs.cardId)),
    ])..where(_db.cards.learnerId.equals(_learnerId))).get();
    return [
      for (final r in rows.map((j) => j.readTable(_db.reviewLogs)))
        ReviewRecord(
          cardId: _cardId(r.cardId),
          rating: Rating.fromValue(r.rating),
          reviewedAt: r.reviewedAt,
          durationMs: r.durationMs,
          wasNew: r.wasNew,
        ),
    ];
  }
}
