import 'package:memory_engine/memory_engine.dart';
import 'package:talaqa/features/memory/card_store.dart';

/// نسخة في الذاكرة من مخزن البطاقات للاختبارات.
class FakeCardStore implements CardStore {
  FakeCardStore([List<StudyCard>? cards]) {
    for (final c in cards ?? const <StudyCard>[]) {
      this.cards[c.id] = c;
    }
  }

  final cards = <String, StudyCard>{};
  final logs = <ReviewRecord>[];

  @override
  Future<List<StudyCard>> allCards() async => cards.values.toList();

  @override
  Future<int> addCards(List<StudyCard> list) async {
    var added = 0;
    for (final c in list) {
      if (cards.containsKey(c.id)) continue;
      cards[c.id] = c;
      added++;
    }
    return added;
  }

  @override
  Future<void> saveReview(StudyCard updated, ReviewRecord log) async {
    cards[updated.id] = updated;
    logs.add(log);
  }

  @override
  Future<List<ReviewRecord>> reviewLogs() async => logs;
}
