import 'dart:async';

import 'package:flutter/gestures.dart' show LongPressGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../audio/audio_packs_screen.dart';
import '../family/github_sync.dart';
import '../family/parent_dashboard.dart' show askParentPin;
import '../family/profile_screens.dart';
import '../home/home_screen.dart' show LevelScreen;
import '../memory/review_screen.dart';
import '../more/more_screen.dart';
import '../progress/progress_screen.dart';
import '../session/session_providers.dart' show homeStateProvider;
import 'kids_data.dart';
import 'kids_round.dart';
import 'kids_widgets.dart';

/// رئيسية الطفل حسب فئته: للصغار صور فقط، ولمن بعدهم نجوم وأنشطة، وللأكبر درس اليوم أيضاً.
/// لا أشرطة تنقل ولا إعدادات: ما يخص الكبار خلف «للوالدين».
class KidsHome extends ConsumerStatefulWidget {
  const KidsHome({super.key, required this.age});
  final AgeGroup age;

  @override
  ConsumerState<KidsHome> createState() => _KidsHomeState();
}

class _KidsHomeState extends ConsumerState<KidsHome> {
  /// أول مستوى يفتحه «درس اليوم» قبل أن يختار أحد الوالدين غيره.
  static const _firstStage = (id: 'pre_a1', code: 'Pre-A1');

  bool get _little => widget.age == AgeGroup.little;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) offerPack(context, ref, 'kids', title: S.kidsPackAsk, body: S.kidsPackBody);
    });
  }

  Future<void> _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _openTheme(KidsContent content, KidsTheme t) async {
    final group = content.groups[widget.age]!;
    await _push(
      _little
          ? KidsRoundScreen(content: content, theme: t, group: group, activities: group.activities, little: true)
          : KidsThemeScreen(content: content, theme: t, group: group),
    );
    if (!mounted) return;
    ref.invalidate(kidsProgressProvider);
    ref.invalidate(homeStateProvider); // يُعاد حساب الوقت والسلسلة.
    unawaited(autoSync(ref));
  }

  Future<void> _openLesson() async {
    if (!await ref.read(stageChosenProvider.future)) {
      await selectStage(ref, _firstStage.id);
      if (!mounted) return;
      await offerStagePack(context, ref, _firstStage.id, _firstStage.code);
    }
    if (mounted) await _push(const LevelScreen());
  }

  Future<void> _openParents() async {
    if (await askParentPin(context, ref) && mounted) await _push(const MoreScreen());
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(kidsContentProvider).value;
    final progress = ref.watch(kidsProgressProvider).value ?? const KidsProgress();
    final profile = ref.watch(activeProfileProvider).value;
    final voice = ref.watch(kidsVoiceProvider); // يجهّز الصوت قبل أول لمسة.
    return Theme(
      data: kidsTheme(context),
      child: Builder(
        builder: (context) {
          if (content == null || profile == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final group = content.groups[widget.age]!;
          final themes = [
            for (final t in content.themes)
              if (!_little || t.little) t,
          ];
          return Listener(
            onPointerUp: (_) => voice.unlock(),
            child: Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          sliver: SliverToBoxAdapter(child: _header(context, profile, progress)),
                        ),
                        if (widget.age == AgeGroup.older)
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                            sliver: SliverToBoxAdapter(child: _olderTop(context)),
                          ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          sliver: SliverGrid.builder(
                            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: group.tileExtent,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: _little ? 1 : .86,
                            ),
                            itemCount: themes.length,
                            itemBuilder: (context, i) => _ThemeTile(
                              theme: themes[i],
                              little: _little,
                              earned: progress.stars[themes[i].id]?.length ?? 0,
                              of: group.activities.length,
                              onTap: () => _openTheme(content, themes[i]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, Profile profile, KidsProgress progress) {
    final text = Theme.of(context).textTheme;
    if (_little) {
      // الخروج بضغطة طويلة، حتى لا يصل الصغير إلى حسابات غيره بلمسة عابرة.
      return Row(
        children: [
          ProfileAvatar(profile.avatar, size: 56),
          const SizedBox(width: 12),
          Expanded(child: Text(profile.name, style: text.headlineSmall)),
          _HoldButton(
            holdMs: ref.watch(kidsContentProvider).value?.exitHoldMs ?? 1500,
            onHeld: () => _push(const ProfilePickerScreen()),
          ),
        ],
      );
    }
    return Row(
      children: [
        Tooltip(
          message: S.switchProfile,
          child: KidsTap(
            label: S.switchProfile,
            radius: 32,
            onTap: () => _push(const ProfilePickerScreen()),
            child: ProfileAvatar(profile.avatar, size: 56),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.kidsHello(profile.name), style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              Semantics(
                label: S.kidsStars(progress.total),
                excludeSemantics: true,
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFE8A200), size: 24),
                    Text(' ${progress.total}', style: text.titleMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: S.kidsParents,
          iconSize: 26,
          onPressed: _openParents,
          icon: const Icon(Icons.lock_outline_rounded),
        ),
      ],
    );
  }

  Widget _olderTop(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        KidsTap(
          label: S.kidsLesson,
          onTap: _openLesson,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(28)),
            child: Row(
              spacing: 14,
              children: [
                Icon(Icons.play_circle_fill_rounded, size: 48, color: c.onPrimary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.kidsLesson,
                        style: theme.textTheme.titleLarge?.copyWith(color: c.onPrimary, fontWeight: FontWeight.w700),
                      ),
                      Text(S.kidsLessonHint, style: theme.textTheme.bodyLarge?.copyWith(color: c.onPrimary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          spacing: 10,
          children: [
            for (final (label, icon, page) in [
              (S.kidsReview, Icons.style_rounded, const ReviewScreen() as Widget),
              (S.kidsProgress, Icons.insights_rounded, const ProgressScreen() as Widget),
            ])
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: () => _push(page),
                  icon: Icon(icon),
                  label: Text(label, style: const TextStyle(fontSize: 17)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(S.kidsGames, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.theme,
    required this.little,
    required this.earned,
    required this.of,
    required this.onTap,
  });
  final KidsTheme theme;
  final bool little;
  final int earned, of;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kidsTheme(context, theme.colour);
    return KidsTap(
      label: theme.ar,
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(color: t.colorScheme.primaryContainer, borderRadius: BorderRadius.circular(28)),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KidsPicture(theme.img, size: box.maxWidth * (little ? .68 : .56)),
              const SizedBox(height: 4),
              // الاسم للكبير الجالس مع الصغير، وللطفل القارئ.
              Text(
                theme.ar,
                maxLines: 1,
                style: t.textTheme.titleMedium?.copyWith(
                  color: t.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!little) KidsStars(earned: earned, of: of),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر لا يعمل إلا بضغطة طويلة، ولمسة قصيرة تشرح ذلك للكبير.
class _HoldButton extends StatelessWidget {
  const _HoldButton({required this.holdMs, required this.onHeld});
  final int holdMs;
  final VoidCallback onHeld;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: S.kidsHoldToExit,
    onLongPress: onHeld,
    child: RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: Duration(milliseconds: holdMs)),
          (r) => r.onLongPress = onHeld,
        ),
      },
      child: IconButton(
        iconSize: 26,
        onPressed: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(S.kidsHoldToExit))),
        icon: const Icon(Icons.lock_outline_rounded),
      ),
    ),
  );
}

/// شاشة موضوع: أربعة أنشطة كبيرة بالترتيب، ونجمة لكل نشاط مكتمل. كلها مفتوحة دائماً.
class KidsThemeScreen extends ConsumerWidget {
  const KidsThemeScreen({super.key, required this.content, required this.theme, required this.group});
  final KidsContent content;
  final KidsTheme theme;
  final KidsGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stars = ref.watch(kidsProgressProvider).value?.stars[theme.id] ?? const <KidsActivity>{};
    final next = group.activities.where((a) => !stars.contains(a)).firstOrNull;
    return Theme(
      data: kidsTheme(context, theme.colour),
      child: Builder(
        builder: (context) {
          final t = Theme.of(context);
          final c = t.colorScheme;
          return Scaffold(
            appBar: AppBar(title: Text(theme.ar), backgroundColor: Colors.transparent),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(child: KidsPicture(theme.img, size: 140)),
                    const SizedBox(height: 20),
                    for (final a in group.activities)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: KidsTap(
                          label: S.kidsActivity(a.name),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    KidsRoundScreen(content: content, theme: theme, group: group, activities: [a]),
                              ),
                            );
                            ref.invalidate(kidsProgressProvider);
                          },
                          child: Ink(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            decoration: BoxDecoration(
                              // النشاط التالي ملوّن، والباقي أهدأ: يعرف الطفل أين يبدأ دون شرح.
                              color: a == next ? c.primary : c.primaryContainer,
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Row(
                              spacing: 16,
                              children: [
                                Icon(
                                  kidsActivityIcon(a),
                                  size: 36,
                                  color: a == next ? c.onPrimary : c.onPrimaryContainer,
                                ),
                                Expanded(
                                  child: Text(
                                    S.kidsActivity(a.name),
                                    style: t.textTheme.titleLarge?.copyWith(
                                      color: a == next ? c.onPrimary : c.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (stars.contains(a))
                                  const Icon(Icons.star_rounded, size: 34, color: Color(0xFFE8A200)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
