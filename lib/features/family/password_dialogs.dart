import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/strings.dart';
import 'learner_stats.dart' show familyConfigProvider;
import 'parent_dashboard.dart' show askParentPin;

/// يفتح الحساب بعد كلمة مروره. أول مرة يختارها صاحبه؛ والصغار (من 2 إلى 5) لا يُطلب منهم
/// شيء ما لم يضع لهم أحد الوالدين كلمة مرور. يعيد true إن سُمح بالدخول.
Future<bool> unlockProfile(BuildContext context, WidgetRef ref, Profile p) async {
  final has = await ref.read(hasPasswordProvider(p.id).future);
  if (!has && await ref.read(ageGroupProvider(p.id).future) == AgeGroup.little) return true;
  if (!context.mounted) return false;
  if (has) return askPassword(context, ref, p);
  if (!await createPassword(context, ref, p)) return false;
  // رمز الوالدين هو طريق استعادة كلمة مرور منسية، فيوضع مع أول كلمة مرور لأحدهما.
  if (p.isParent && context.mounted && !await ref.read(hasParentPinProvider.future) && context.mounted) {
    await askParentPin(context, ref, forceCreate: true);
  }
  return true;
}

Future<bool> askPassword(BuildContext context, WidgetRef ref, Profile p) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AskDialog(profile: p),
    ) ??
    false;

/// يضع كلمة مرور جديدة (مرتين للتأكد). يعيد true إن حُفظت.
Future<bool> createPassword(BuildContext context, WidgetRef ref, Profile p) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CreateDialog(profile: p),
    ) ??
    false;

/// خانة كلمة مرور بزر إظهار، من اليسار إلى اليمين.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.error,
    this.helper,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _show = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    autofocus: widget.autofocus,
    obscureText: !_show,
    autocorrect: false,
    enableSuggestions: false,
    textDirection: TextDirection.ltr,
    style: const TextStyle(fontSize: 20),
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: widget.error,
      errorMaxLines: 2,
      helperText: widget.helper,
      helperMaxLines: 2,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: _show ? S.passwordHide : S.passwordShow,
        icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
        onPressed: () => setState(() => _show = !_show),
      ),
    ),
    onChanged: widget.onChanged,
    onSubmitted: (_) => widget.onSubmitted?.call(),
  );
}

class _AskDialog extends ConsumerStatefulWidget {
  const _AskDialog({required this.profile});
  final Profile profile;

  @override
  ConsumerState<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends ConsumerState<_AskDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_text.text.isEmpty) return;
    final ok = await checkPassword(ref, widget.profile.id, _text.text);
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop(true);
    setState(() => _error = S.passwordWrong);
    _text.clear();
  }

  /// النسيان: رمز الوالدين ثم كلمة جديدة. إن لم يوجد رمز فلا يُنشأ هنا، وإلا فتح أي أحد أي حساب.
  Future<void> _forgot() async {
    if (!await ref.read(hasParentPinProvider.future)) {
      if (mounted) setState(() => _error = S.passwordNoPin);
      return;
    }
    if (!mounted || !await askParentPin(context, ref) || !mounted) return;
    if (await createPassword(context, ref, widget.profile) && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(S.passwordOf(widget.profile.name)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(
          controller: _text,
          label: S.password,
          error: _error,
          autofocus: true,
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: _submit,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: _forgot, child: const Text(S.passwordForgot)),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text(S.cancel)),
      FilledButton(onPressed: _text.text.isEmpty ? null : _submit, child: const Text(S.pinOpen)),
    ],
  );
}

class _CreateDialog extends ConsumerStatefulWidget {
  const _CreateDialog({required this.profile});
  final Profile profile;

  @override
  ConsumerState<_CreateDialog> createState() => _CreateDialogState();
}

class _CreateDialogState extends ConsumerState<_CreateDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _errorA, _errorB;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final min = (await ref.read(familyConfigProvider.future)).passwordMinLength;
    if (!mounted) return;
    setState(() {
      _errorA = _a.text.length < min ? S.passwordShort(min) : null;
      _errorB = _errorA == null && _a.text != _b.text ? S.passwordMismatch : null;
    });
    if (_errorA != null || _errorB != null) return;
    await setPassword(ref, widget.profile.id, _a.text);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final min = ref.watch(familyConfigProvider).value?.passwordMinLength ?? 4;
    return AlertDialog(
      title: Text(S.passwordNewFor(widget.profile.name)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(S.passwordNewHint(min)),
            PasswordField(
              controller: _a,
              label: S.password,
              error: _errorA,
              autofocus: true,
              onChanged: (_) => setState(() => _errorA = null),
            ),
            PasswordField(
              controller: _b,
              label: S.passwordRepeat,
              error: _errorB,
              onChanged: (_) => setState(() => _errorB = null),
              onSubmitted: _submit,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text(S.cancel)),
        FilledButton(onPressed: _submit, child: const Text(S.save)),
      ],
    );
  }
}
