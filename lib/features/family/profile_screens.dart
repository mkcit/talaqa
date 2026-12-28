import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import '../kids/kids_home.dart';
import '../shell/adaptive_shell.dart';
import 'github_sync.dart';
import 'learner_stats.dart' show familyConfigProvider;
import 'password_dialogs.dart';

/// أول ما يظهر: إن كان على الجهاز أكثر من حساب ولم يختر أحدٌ حسابه في هذا التشغيل
/// تظهر «من يتعلّم الآن؟»، وإلا فالتطبيق مباشرة.
class ProfileGate extends ConsumerStatefulWidget {
  const ProfileGate({super.key});

  @override
  ConsumerState<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends ConsumerState<ProfileGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // مزامنة الأسرة صامتة عند الفتح والعودة إلى التطبيق (إن كانت مفعّلة على هذا الجهاز).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) autoSync(ref);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) autoSync(ref);
  }

  @override
  Widget build(BuildContext context) {
    final local = ref.watch(localProfilesProvider).value;
    final gate = ref.watch(profileGateProvider);
    if (local == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (gate == GateState.locked) return const ProfilePickerScreen();
    if (gate == GateState.start) {
      final hasPassword = ref.watch(hasPasswordProvider(local.first.id)).value;
      if (hasPassword == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (local.length > 1 || hasPassword) return const ProfilePickerScreen();
    }
    final age = ref.watch(activeAgeGroupProvider).value;
    if (age == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // مفتاح لكل فئة: عند التبديل تُبنى الشاشة من جديد.
    return age.isKid ? KidsHome(key: ValueKey(age), age: age) : const AdaptiveShell();
  }
}

/// «تبديل الحساب»: يقفل الحساب المفتوح أولاً، فلا يعود إليه أحد بزر الرجوع.
void openProfilePicker(BuildContext context, WidgetRef ref) {
  Navigator.of(context).popUntil((r) => r.isFirst);
  lockProfile(ref);
}

/// «من يتعلّم الآن؟». لا رجوع منها: الدخول بكلمة مرور الحساب.
class ProfilePickerScreen extends ConsumerWidget {
  const ProfilePickerScreen({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref, Profile p) async {
    if (await unlockProfile(context, ref, p)) await switchProfile(ref, p.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profiles = ref.watch(localProfilesProvider).value ?? const [];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(S.whoIsLearning, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 28),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 20,
                  runSpacing: 22,
                  children: [
                    for (final p in profiles)
                      _ProfileTile(
                        avatar: p.avatar,
                        name: p.name,
                        badge: p.isParent ? S.parentBadge : null,
                        locked: ref.watch(hasPasswordProvider(p.id)).value ?? false,
                        onTap: () => _pick(context, ref, p),
                      ),
                    _ProfileTile(avatar: '+', name: S.addProfile, onTap: () => showProfileEditor(context, ref)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.avatar, required this.name, required this.onTap, this.badge, this.locked = false});
  final String avatar;
  final String name;
  final String? badge;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Semantics(
      button: true,
      label: name,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 104,
          child: Column(
            spacing: 6,
            children: [
              Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surfaceContainerHigh,
                  border: Border.all(color: c.outlineVariant),
                ),
                child: avatar == '+'
                    ? Icon(Icons.add_rounded, size: 40, color: c.primary)
                    : ProfileAvatar(avatar, size: 72),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  if (locked) Icon(Icons.lock_rounded, size: 14, color: c.onSurfaceVariant),
                  Flexible(
                    child: Text(name, textAlign: TextAlign.center, maxLines: 2, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
              if (badge != null) Text(badge!, style: theme.textTheme.labelSmall?.copyWith(color: c.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// إنشاء حساب أو تعديله. يعيد true إن حُفظ.
Future<bool> showProfileEditor(BuildContext context, WidgetRef ref, {Profile? edit, bool allowHide = false}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProfileEditor(edit: edit, allowHide: allowHide),
  );
  return saved ?? false;
}

class _ProfileEditor extends ConsumerStatefulWidget {
  const _ProfileEditor({this.edit, this.allowHide = false});
  final Profile? edit;
  final bool allowHide;

  @override
  ConsumerState<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<_ProfileEditor> {
  late final _name = TextEditingController(text: widget.edit?.name ?? '');
  late String _avatar = widget.edit?.avatar ?? profileAvatars[1];
  late bool _parent = widget.edit?.isParent ?? false;
  AgeGroup _age = AgeGroup.adult;
  final _password = TextEditingController();
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    if (widget.edit case final p?) {
      ref.read(ageGroupProvider(p.id).future).then((a) {
        if (mounted) setState(() => _age = a);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    if (widget.edit case final p?) {
      await updateProfile(ref, p.id, name: name, avatar: _avatar, isParent: _parent);
      await setAgeGroup(ref, p.id, _parent ? AgeGroup.adult : _age);
    } else {
      final min = (await ref.read(familyConfigProvider.future)).passwordMinLength;
      final password = _password.text;
      // للصغار اختيارية: من لا يقرأ لا يكتب كلمة مرور.
      final optional = !_parent && _age == AgeGroup.little;
      if (password.length < min && !(optional && password.isEmpty)) {
        if (mounted) setState(() => _passwordError = S.passwordShort(min));
        return;
      }
      await addProfile(
        ref,
        name: name,
        avatar: _avatar,
        isParent: _parent,
        ageGroup: _parent ? AgeGroup.adult : _age,
        password: password.isEmpty ? null : password,
      );
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(widget.edit == null ? S.addProfile : S.editProfile, style: theme.textTheme.titleLarge),
          TextField(
            controller: _name,
            autofocus: widget.edit == null,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: S.profileName, border: OutlineInputBorder()),
            onSubmitted: (_) => _save(),
          ),
          Text(S.profileAvatar, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in profileAvatars)
                Semantics(
                  button: true,
                  selected: a == _avatar,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _avatar = a),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: a == _avatar ? theme.colorScheme.primary : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ProfileAvatar(a, size: 42),
                    ),
                  ),
                ),
            ],
          ),
          if (!_parent) ...[
            Text(S.profileAge, style: theme.textTheme.titleSmall),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in AgeGroup.values)
                  ChoiceChip(
                    label: Text(S.ageGroup(a.name)),
                    selected: a == _age,
                    onSelected: (_) => setState(() => _age = a),
                  ),
              ],
            ),
            Text(S.ageGroupHint(_age.name), style: theme.textTheme.bodySmall),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(S.profileIsParent),
            subtitle: const Text(S.profileIsParentHint),
            value: _parent,
            onChanged: (v) => setState(() => _parent = v),
          ),
          if (widget.edit == null)
            PasswordField(
              controller: _password,
              label: !_parent && _age == AgeGroup.little ? S.passwordOptional : S.password,
              helper: S.passwordNewHint(ref.watch(familyConfigProvider).value?.passwordMinLength ?? 4),
              error: _passwordError,
              onChanged: (_) => setState(() => _passwordError = null),
            ),
          FilledButton(onPressed: _save, child: const Text(S.save)),
          if (widget.allowHide && widget.edit != null)
            TextButton.icon(
              icon: const Icon(Icons.visibility_off_outlined),
              label: const Text(S.profileHide),
              onPressed: () async {
                await updateProfile(ref, widget.edit!.id, archived: true);
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.profileHidden)));
                }
              },
            ),
        ],
      ),
    );
  }
}

/// رمز الحساب: أيقونة مضمّنة على لون ثابت لكل رمز.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar(this.avatar, {super.key, this.size = 40});
  final String avatar;
  final double size;

  static const _icons = {
    'lion': (Icons.pets_rounded, Color(0xFFE0A030)),
    'rocket': (Icons.rocket_launch_rounded, Color(0xFF5B6CD9)),
    'ball': (Icons.sports_soccer_rounded, Color(0xFF2E9E5B)),
    'palette': (Icons.palette_rounded, Color(0xFFD9558A)),
    'book': (Icons.menu_book_rounded, Color(0xFF8A5BD9)),
    'star': (Icons.star_rounded, Color(0xFFD29A10)),
    'moon': (Icons.nightlight_round, Color(0xFF3F5A8A)),
    'flower': (Icons.local_florist_rounded, Color(0xFFE06A50)),
    'music': (Icons.music_note_rounded, Color(0xFF1E9AAE)),
    'bike': (Icons.directions_bike_rounded, Color(0xFF6A8A2E)),
    'leaf': (Icons.eco_rounded, Color(0xFF3B9E7A)),
    'face': (Icons.face_rounded, Color(0xFFB0703A)),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _icons[avatar] ?? (Icons.person_rounded, Theme.of(context).colorScheme.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Icon(icon, color: Colors.white, size: size * .58),
    );
  }
}

/// زر الحساب المفتوح في أعلى الرئيسية: يفتح «تبديل الحساب».
class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(activeProfileProvider).value;
    if (p == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Tooltip(
        message: S.learningAs(p.name),
        child: ActionChip(
          avatar: ProfileAvatar(p.avatar, size: 24),
          label: Text(p.name),
          onPressed: () => openProfilePicker(context, ref),
        ),
      ),
    );
  }
}
