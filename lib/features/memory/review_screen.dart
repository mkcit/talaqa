import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/ui/strings.dart';
import '../guide/guide.dart';
import '../session/session_providers.dart';
import 'review_view.dart';

/// قسم "المراجعة": كل البطاقات المستحقة والجديدة المتاحة اليوم، خارج الجلسة.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  /// بلا حد عملي: الطابور نفسه يقتصر على المستحق والجديد المسموح.
  static const _noLimit = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final audio = ref.watch(audioDepsProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.navReview)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            GuideCard(id: 'review', guide: reviewGuide, prefs: ref.watch(guidePrefsProvider).value),
            switch (state) {
              AsyncData(:final value) =>
                ReviewSessionView(deps: value.memory, stageCode: value.stageCode, limit: _noLimit, audio: audio),
              AsyncError() => const Text(S.failed),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ]),
        ),
      ),
    );
  }
}
