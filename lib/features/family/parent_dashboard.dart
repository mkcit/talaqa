import 'package:assessment_engine/assessment_engine.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/en_text.dart';
import '../../core/ui/strings.dart';
import 'github_sync.dart';
import 'learner_stats.dart';
import 'password_dialogs.dart';
import 'profile_screens.dart';
import 'stats_widgets.dart';

/// يطلب رمز الوالدين (أو ينشئه أول مرة) ثم يفتح اللوحة.
Future<void> openParentDashboard(BuildContext context, WidgetRef ref) async {
  final ok = await askParentPin(context, ref);
  if (ok && context.mounted) {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ParentDashboard()));
  }
}

/// يعيد true إن أُدخل الرمز الصحيح أو أُنشئ رمز جديد.
Future<bool> askParentPin(BuildContext context, WidgetRef ref, {bool forceCreate = false}) async {
  final create = forceCreate || !await ref.read(hasParentPinProvider.future);
  if (create && !forceCreate) {
    // الرمز الأول يضعه أحد الوالدين من حسابه. إن لم يكن على الجهاز حساب والدين فلا مانع.
    final local = await ref.read(localProfilesProvider.future);
    final active = await ref.read(activeProfileProvider.future);
    if (local.any((p) => p.isParent) && !active.isParent) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.pinByParentOnly)));
      }
      return false;
    }
  }
  if (!context.mounted) return false;
  final ok = await showDialog<bool>(
    context: context,
    // لمسة خارج المربع لا تغلقه أثناء الكتابة.
    barrierDismissible: false,
    builder: (_) => _PinDialog(create: create),
  );
  return ok ?? false;
}

class _PinDialog extends ConsumerStatefulWidget {
  const _PinDialog({required this.create});
  final bool create;

  @override
  ConsumerState<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends ConsumerState<_PinDialog> {
  final _pin = TextEditingController();
  String? _first;
  String? _error;
  bool _show = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pin.text;
    if (pin.length != 4) return;
    if (!widget.create) {
      if (await checkParentPin(ref, pin)) {
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() => _error = S.pinWrong);
        _pin.clear();
      }
      return;
    }
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      _pin.clear();
    } else if (_first == pin) {
      await setParentPin(ref, pin);
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(() {
        _first = null;
        _error = S.pinMismatch;
      });
      _pin.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = !widget.create ? null : (_first == null ? 1 : 2);
    // لا تأكيد تلقائي عند الرقم الرابع: المستخدم يراجع ما كتبه ثم يضغط الزر.
    return AlertDialog(
      title: Text(!widget.create ? S.enterPin : (_first == null ? S.createPin : S.confirmPin)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (step != null) Text(S.pinStep(step), style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
          TextField(
            key: ValueKey(step),
            controller: _pin,
            autofocus: true,
            obscureText: !_show,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            maxLength: 4,
            style: const TextStyle(fontSize: 28, letterSpacing: 12),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              errorText: _error,
              counterText: '',
              suffixIcon: IconButton(
                tooltip: _show ? S.pinHide : S.pinShow,
                icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _show = !_show),
              ),
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text(S.cancel)),
        FilledButton(
          onPressed: _pin.text.length == 4 ? _submit : null,
          child: Text(switch (step) {
            null => S.pinOpen,
            1 => S.pinNext,
            _ => S.save,
          }),
        ),
      ],
    );
  }
}

class ParentDashboard extends ConsumerWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(allProfilesProvider).value ?? const [];
    final config = ref.watch(familyConfigProvider).value;
    final now = DateTime.now();
    // التنبيهات أولاً: من انقطع عن التدريب أياماً (للأبناء، لا لأحد الوالدين).
    final alerts = [
      for (final p in profiles)
        if (!p.isParent && config != null)
          if (ref.watch(learnerStatsProvider(p.id)).value?.daysSinceActive(now) case final d?
              when d >= config.inactiveAlertDays)
            S.inactiveAlert(p.name, d),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text(S.parentDashboard)),
      body: RefreshIndicator(
        onRefresh: () async {
          await autoSyncNow(context, ref, silent: true);
          ref.invalidate(allProfilesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final a in alerts)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(leading: const Icon(Icons.notifications_active_outlined), title: Text(a)),
              ),
            Text(S.membersOnThisDevice, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final p in profiles) _MemberCard(profile: p),
            const SizedBox(height: 16),
            const _SyncCard(),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.password_rounded),
              title: const Text(S.changePin),
              onTap: () async {
                if (await askParentPin(context, ref, forceCreate: true) && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.pinChanged)));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {
  const _MemberCard({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(learnerStatsProvider(profile.id)).value;
    final stages = ref.watch(availableStagesProvider).value ?? const [];
    final stageCode = [
      for (final st in stages)
        if (st.id == s?.stageId) st.code,
    ].firstOrNull;
    final since = s?.daysSinceActive(DateTime.now());
    return Card(
      child: ExpansionTile(
        leading: ProfileAvatar(profile.avatar),
        title: Text(profile.name),
        subtitle: Text(
          [
            if (profile.isParent) S.parentBadge,
            if (!profile.local) S.otherDevice,
            if (stageCode != null) '${S.levelNow} ${S.level(stageCode)}',
            since == null ? S.neverActive : S.lastActiveDays(since),
          ].join(' · '),
        ),
        trailing: s == null ? null : Text(S.minutes(s.weekMinutes), style: theme.textTheme.labelLarge),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (s != null) ...[
            Row(
              children: [
                Expanded(
                  child: _Small(value: '${s.lessonsDone}', label: S.lessonsDoneLabel),
                ),
                Expanded(
                  child: _Small(value: '${s.streak.current}', label: S.streakLabel),
                ),
                Expanded(
                  child: _Small(value: '${s.activeDays}', label: S.statDays),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TrainingSummaryView(stats: s, ownView: false),
            const SizedBox(height: 12),
            Text(S.skillsLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            _Skills(level: s.level),
          ],
          if (profile.local)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text(S.editProfile),
                    onPressed: () => showProfileEditor(context, ref, edit: profile, allowHide: true),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.key_rounded),
                    label: const Text(S.passwordReset),
                    onPressed: () async {
                      if (await createPassword(context, ref, profile) && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.passwordSaved)));
                      }
                    },
                  ),
                  if (ref.watch(ageGroupProvider(profile.id)).value == AgeGroup.little &&
                      (ref.watch(hasPasswordProvider(profile.id)).value ?? false))
                    TextButton.icon(
                      icon: const Icon(Icons.lock_open_rounded),
                      label: const Text(S.passwordRemove),
                      onPressed: () => removePassword(ref, profile.id),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Small extends StatelessWidget {
  const _Small({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        Text(label, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.level});
  final DayLevel? level;

  @override
  Widget build(BuildContext context) {
    final l = level;
    if (l == null || l.smoothed.isEmpty) return const Text(S.skillsNotYet);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (l.reading case final r?) Text('${S.levelNow}: ${S.level(r.stageCode)}', style: theme.textTheme.titleSmall),
        for (final d in Dimension.values)
          if (l.smoothed[d] case final v?)
            Row(
              spacing: 8,
              children: [
                SizedBox(width: 92, child: Text(d.labelAr)),
                // المقياس من 1 (Pre-A1) إلى 6 (C1) تقريباً.
                Expanded(child: LinearProgressIndicator(value: (v / 6).clamp(0, 1), minHeight: 8)),
                SizedBox(width: 34, child: Text(v.toStringAsFixed(1), textAlign: TextAlign.end)),
              ],
            ),
      ],
    );
  }
}

/// «زامن الآن» مع رسالة بالنتيجة.
Future<void> autoSyncNow(BuildContext context, WidgetRef ref, {bool silent = false}) async {
  final sync = ref.read(githubSyncProvider);
  if (await sync.settings() == null) return;
  String msg;
  try {
    final r = await sync.run();
    msg = S.syncDone(r.up, r.down);
  } on SyncException catch (e) {
    msg = S.syncFailed(e.message);
  } catch (e) {
    msg = S.syncFailed('لا اتصال بالإنترنت.');
  }
  ref.invalidate(syncSettingsProvider);
  ref.invalidate(allProfilesProvider);
  if (!silent && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

class _SyncCard extends ConsumerStatefulWidget {
  const _SyncCard();

  @override
  ConsumerState<_SyncCard> createState() => _SyncCardState();
}

class _SyncCardState extends ConsumerState<_SyncCard> {
  final _repo = TextEditingController();
  final _token = TextEditingController();
  bool _busy = false;
  bool _editing = false;

  @override
  void dispose() {
    _repo.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = _repo.text.trim();
    if (!RegExp(r'^[\w.-]+/[\w.-]+$').hasMatch(repo) || _token.text.trim().isEmpty) return;
    await ref.read(githubSyncProvider).save(repo, _token.text);
    _token.clear();
    setState(() => _editing = false);
    ref.invalidate(syncSettingsProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.syncSaved)));
    await _sync();
  }

  Future<void> _sync() async {
    setState(() => _busy = true);
    await autoSyncNow(context, ref);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(syncSettingsProvider).value;
    final showForm = s == null || _editing;
    if (_repo.text.isEmpty && s != null) _repo.text = s.repo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 8,
              children: [
                const Icon(Icons.sync_rounded),
                Expanded(child: Text(S.syncTitle, style: theme.textTheme.titleMedium)),
              ],
            ),
            Text(S.syncSubtitle, style: theme.textTheme.bodySmall),
            if (showForm) ...[
              Text(S.syncHelp, style: theme.textTheme.bodyMedium),
              TextField(
                controller: _repo,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: S.syncRepo,
                  hintText: 'mkcit/talaqa-family',
                  border: OutlineInputBorder(),
                ),
              ),
              TextField(
                controller: _token,
                obscureText: true,
                textDirection: TextDirection.ltr,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: S.syncToken,
                  helperText: S.syncTokenHint,
                  helperMaxLines: 2,
                  border: OutlineInputBorder(),
                ),
              ),
              FilledButton(onPressed: _save, child: const Text(S.save)),
            ] else ...[
              EnText(s.repo),
              Text(s.lastAt == null ? S.syncOff : S.syncLast(_when(s.lastAt!)), style: theme.textTheme.bodySmall),
              FilledButton.icon(
                onPressed: _busy ? null : _sync,
                icon: _busy
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync_rounded),
                label: const Text(S.syncNow),
              ),
              Row(
                children: [
                  TextButton(onPressed: () => setState(() => _editing = true), child: const Text(S.edit)),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await ref.read(githubSyncProvider).clear();
                      ref.invalidate(syncSettingsProvider);
                    },
                    child: const Text(S.syncRemove),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _when(DateTime t) =>
      '${t.year}/${t.month}/${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
