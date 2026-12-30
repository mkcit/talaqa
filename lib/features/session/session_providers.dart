import 'dart:convert';

import 'package:curriculum/curriculum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:session_engine/session_engine.dart';

import '../../core/providers.dart';
import '../memory/memory_providers.dart';
import 'session_store.dart';

abstract final class SessionAssets {
  static const config = 'assets/config/session.config.json';
  static const partnerPrompt = 'assets/prompts/partner.txt';
}

final sessionConfigProvider = FutureProvider<SessionConfig>((ref) async {
  final text = await ref.read(assetReaderProvider)(SessionAssets.config);
  return SessionConfig.fromJson(jsonDecode(text) as Map<String, dynamic>);
});

final partnerTemplateProvider = FutureProvider<String>(
  (ref) => ref.read(assetReaderProvider)(SessionAssets.partnerPrompt),
);

final sessionStoreProvider = FutureProvider<SessionStore>((ref) async {
  final learner = await ref.watch(learnerIdProvider.future);
  return DriftSessionStore(ref.watch(databaseProvider), ref.watch(eventLogProvider), learner);
});

/// جلسة جارية مع وحدتها ودرسها، بعد التأكد أنهما ما زالا في المحتوى.
class ResumableSession {
  const ResumableSession({required this.session, required this.unit, required this.lesson});
  final ActiveSession session;
  final Unit unit;
  final Lesson lesson;
}

/// كل ما تحتاجه الشاشة الرئيسية لتجيب: ماذا أفعل اليوم؟
class HomeState {
  const HomeState({
    required this.content,
    required this.config,
    required this.partnerTemplate,
    required this.store,
    required this.next,
    required this.resumable,
    required this.memory,
    this.completed = const {},
  });

  final ContentStatus content;
  final SessionConfig config;
  final String partnerTemplate;
  final SessionStore store;
  final NextLesson? next;
  final ResumableSession? resumable;
  final MemoryDeps memory;

  /// الدروس المكتملة بجلسة كاملة (معرّفاتها تبدأ بمعرّف المرحلة).
  final Set<String> completed;

  String get stageCode => content.stage?.code ?? '';

  /// أقرب درس منجز قبل [lessonId]، أو آخر درس منجز إن انتهت دروس المستوى.
  NextLesson? lessonBefore(String? lessonId) => switch (content.stage) {
    final stage? => previousLesson(
      stage: stage,
      units: {for (final u in content.units) u.id: u},
      completedLessonIds: completed,
      lessonId: lessonId ?? '',
    ),
    _ => null,
  };
}

final homeStateProvider = FutureProvider<HomeState>((ref) async {
  final content = await ref.watch(contentStatusProvider.future);
  final config = await ref.watch(sessionConfigProvider.future);
  final template = await ref.watch(partnerTemplateProvider.future);
  final store = await ref.watch(sessionStoreProvider.future);
  final memory = await ref.watch(memoryDepsProvider.future);
  final units = {for (final u in content.units) u.id: u};

  final active = await store.loadActive();
  ResumableSession? resumable;
  if (active != null) {
    final unit = units[active.unitId];
    final lesson = unit?.lessons.where((l) => l.id == active.lessonId).firstOrNull;
    if (unit != null && lesson != null) {
      resumable = ResumableSession(session: active, unit: unit, lesson: lesson);
    }
  }

  final stage = content.stage;
  final completed = await store.completedLessonIds();
  return HomeState(
    content: content,
    config: config,
    partnerTemplate: template,
    store: store,
    next: stage == null
        ? null
        : nextLesson(stage: stage, units: units, completedLessonIds: completed),
    resumable: resumable,
    memory: memory,
    completed: completed,
  );
});

/// أرقام المراجعة في الرئيسية، تُحدَّث كلما ظهرت الرئيسية.
final reviewCountsProvider = FutureProvider<ReviewCounts>((ref) async {
  final h = await ref.watch(homeStateProvider.future);
  final cards = await h.memory.store.allCards();
  final logs = await h.memory.store.reviewLogs();
  return countReviews(cards, logs, h.memory.config, h.stageCode, DateTime.now().toUtc());
});
