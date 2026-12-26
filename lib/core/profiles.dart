import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'db/database.dart';
import 'providers.dart';

/// حسابات الأسرة على الجهاز. كل حساب متعلّم مستقل ببياناته وإعداداته،
/// وحساب أحد الوالدين يفتح لوحة المتابعة برمز.
abstract final class ProfileKeys {
  /// الحساب المفتوح على هذا الجهاز.
  static const active = 'activeLearner';

  /// بصمة رمز الوالدين (لا يُحفظ الرمز نفسه).
  static const parentPin = 'parentPin';

  /// الفئة العمرية (مفتاح لكل متعلم).
  static const ageGroup = 'ageGroup';
}

/// مفتاح إعداد يخص متعلماً واحداً (المرحلة، سرعة الصوت، موعد التذكير).
String learnerKey(String key, String learnerId) => '$key@$learnerId';

/// رموز الحسابات: أسماء أيقونات مضمّنة في التطبيق (لا تحتاج خط إيموجي من الإنترنت).
const profileAvatars = [
  'lion', 'rocket', 'ball', 'palette', 'book', 'star', 'moon', 'flower', 'music', 'bike', 'leaf', 'face', //
];

/// الفئة العمرية للحساب: تحدد الشاشة التي يراها صاحبه، كما يحدد المستخدم قالب الصفحة.
/// تُحفظ الفئة لا العمر، وهي إعداد للحساب على جهازه.
enum AgeGroup {
  adult,

  /// من 9 إلى 12.
  older,

  /// من 6 إلى 8.
  young,

  /// من سنتين إلى 5.
  little;

  bool get isKid => this != adult;
}

typedef Profile = ({String id, String name, String avatar, bool isParent, bool local, String? homeDeviceId});

Profile profileOf(LearnerRow r, String deviceId) => (
  id: r.id,
  name: r.name,
  avatar: profileAvatars.contains(r.avatar) ? r.avatar! : profileAvatars.first,
  isParent: r.isParent,
  local: r.homeDeviceId == null || r.homeDeviceId == deviceId,
  homeDeviceId: r.homeDeviceId,
);

/// كل الحسابات المعروفة: حسابات هذا الجهاز أولاً ثم ما وصل بالمزامنة.
final allProfilesProvider = FutureProvider<List<Profile>>((ref) async {
  final db = ref.watch(databaseProvider);
  final log = ref.watch(eventLogProvider);
  final device = await log.deviceId();
  // أول تشغيل: يُنشأ الحساب الأول فلا تكون القائمة فارغة أبداً.
  await log.ensureLearner();
  final rows =
      await (db.select(db.learners)
            ..where((l) => l.archived.equals(false))
            ..orderBy([(l) => OrderingTerm.asc(l.createdAt)]))
          .get();
  final all = [for (final r in rows) profileOf(r, device)];
  return [...all.where((p) => p.local), ...all.where((p) => !p.local)];
});

/// حسابات هذا الجهاز (التي يمكن التعلّم بها هنا).
final localProfilesProvider = FutureProvider<List<Profile>>(
  (ref) async => [
    for (final p in await ref.watch(allProfilesProvider.future))
      if (p.local) p,
  ],
);

/// معرّف الحساب المفتوح. إن لم يُختر بعد فأول حساب على الجهاز.
final learnerIdProvider = FutureProvider<String>((ref) async {
  final db = ref.watch(databaseProvider);
  final local = await ref.watch(localProfilesProvider.future);
  final saved = (await (db.select(
    db.appSettings,
  )..where((s) => s.key.equals(ProfileKeys.active))).getSingleOrNull())?.value;
  return local.any((p) => p.id == saved) ? saved! : local.first.id;
});

final activeProfileProvider = FutureProvider<Profile>((ref) async {
  final id = await ref.watch(learnerIdProvider.future);
  return (await ref.watch(allProfilesProvider.future)).firstWhere((p) => p.id == id);
});

final ageGroupProvider = FutureProvider.family<AgeGroup, String>((ref, learnerId) async {
  final db = ref.watch(databaseProvider);
  final row = await (db.select(
    db.appSettings,
  )..where((s) => s.key.equals(learnerKey(ProfileKeys.ageGroup, learnerId)))).getSingleOrNull();
  return AgeGroup.values.asNameMap()[row?.value] ?? AgeGroup.adult;
});

/// فئة الحساب المفتوح.
final activeAgeGroupProvider = FutureProvider<AgeGroup>(
  (ref) async => ref.watch(ageGroupProvider(await ref.watch(learnerIdProvider.future)).future),
);

Future<void> setAgeGroup(WidgetRef ref, String learnerId, AgeGroup group) async {
  final db = ref.read(databaseProvider);
  await db
      .into(db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: learnerKey(ProfileKeys.ageGroup, learnerId), value: group.name),
      );
  ref.invalidate(ageGroupProvider(learnerId));
}

/// هل اختار أحدٌ حسابه في هذا التشغيل؛ قبل ذلك تظهر «من يتعلّم الآن؟» إن كان في الجهاز أكثر من حساب.
class ProfileChosen extends Notifier<bool> {
  @override
  bool build() => false;
  void set() => state = true;
}

final profileChosenProvider = NotifierProvider<ProfileChosen, bool>(ProfileChosen.new);

Future<void> switchProfile(WidgetRef ref, String id) async {
  final db = ref.read(databaseProvider);
  await db.into(db.appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: ProfileKeys.active, value: id));
  ref.read(profileChosenProvider.notifier).set();
  ref.invalidate(learnerIdProvider);
}

/// حساب جديد على هذا الجهاز، ويُفتح مباشرة.
Future<String> addProfile(
  WidgetRef ref, {
  required String name,
  required String avatar,
  bool isParent = false,
  AgeGroup ageGroup = AgeGroup.adult,
}) async {
  final db = ref.read(databaseProvider);
  final id = const Uuid().v4();
  await db
      .into(db.learners)
      .insert(
        LearnersCompanion.insert(
          id: id,
          name: name.trim(),
          createdAt: DateTime.now().toUtc(),
          avatar: Value(avatar),
          isParent: Value(isParent),
          homeDeviceId: Value(await ref.read(eventLogProvider).deviceId()),
        ),
      );
  await setAgeGroup(ref, id, ageGroup);
  ref.invalidate(allProfilesProvider);
  await switchProfile(ref, id);
  return id;
}

Future<void> updateProfile(
  WidgetRef ref,
  String id, {
  String? name,
  String? avatar,
  bool? isParent,
  bool? archived,
}) async {
  final db = ref.read(databaseProvider);
  await (db.update(db.learners)..where((l) => l.id.equals(id))).write(
    LearnersCompanion(
      name: name == null ? const Value.absent() : Value(name.trim()),
      avatar: avatar == null ? const Value.absent() : Value(avatar),
      isParent: isParent == null ? const Value.absent() : Value(isParent),
      archived: archived == null ? const Value.absent() : Value(archived),
    ),
  );
  ref.invalidate(allProfilesProvider);
}

// ─── رمز الوالدين ─────────────────────────────────────────────────────────
// رمز من 4 أرقام يمنع الأبناء من فتح لوحة المتابعة والإعدادات على الجهاز نفسه.
// تُحفظ بصمته مع ملح عشوائي؛ هو قفل عائلي لا حماية من مخترق.

String _pinHash(String salt, String pin) => sha256.convert(utf8.encode('$salt:$pin')).toString();

final hasParentPinProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  return await (db.select(db.appSettings)..where((s) => s.key.equals(ProfileKeys.parentPin))).getSingleOrNull() != null;
});

Future<void> setParentPin(WidgetRef ref, String pin) async {
  final db = ref.read(databaseProvider);
  final salt = const Uuid().v4();
  await db
      .into(db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: ProfileKeys.parentPin, value: '$salt\$${_pinHash(salt, pin)}'),
      );
  ref.invalidate(hasParentPinProvider);
}

Future<bool> checkParentPin(WidgetRef ref, String pin) async {
  final db = ref.read(databaseProvider);
  final row = await (db.select(db.appSettings)..where((s) => s.key.equals(ProfileKeys.parentPin))).getSingleOrNull();
  if (row == null) return false;
  final i = row.value.indexOf('\$');
  return _pinHash(row.value.substring(0, i), pin) == row.value.substring(i + 1);
}
