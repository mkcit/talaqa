import 'dart:convert';

import 'package:archive/archive.dart' show GZipDecoder, GZipEncoder;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/db/database.dart';
import '../../core/db/event_log.dart';
import '../../core/providers.dart';

/// مزامنة الأسرة عبر مستودع GitHub خاص.
///
/// كل جهاز يكتب ملفاً واحداً باسمه (`devices/<deviceId>.json.gz`) فيه حساباته وأحداثه هو فقط،
/// فلا يكتب جهازان في ملف واحد ولا تتعارض الكتابة. ثم يقرأ ملفات الأجهزة الأخرى ويضيف
/// ما لم يعرفه من أحداثها (الحدث بمعرّف UUID لا يتكرر). مثل نسخ ملفات .bak إلى مجلد مشترك
/// يقرأ منه الجميع، لكن المجلد مستودع خاص والوصول إليه برمز محدود.
abstract final class SyncKeys {
  static const repo = 'syncRepo';
  static const token = 'syncToken';
  static const lastAt = 'syncLastAt';
  static const pushedSig = 'syncPushedSig';
  static const seen = 'syncSeen';
}

class SyncException implements Exception {
  const SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}

typedef SyncSettings = ({String repo, String token, DateTime? lastAt});
typedef SyncResult = ({int up, int down});

class GitHubSync {
  GitHubSync(this._db, this._log, {http.Client? client}) : _http = client ?? http.Client();

  final AppDatabase _db;
  final EventLog _log;
  final http.Client _http;

  static const _api = 'https://api.github.com';
  static const _dir = 'devices';
  static const fileFormat = 'talaqa-sync';

  Future<String?> _setting(String key) async =>
      (await (_db.select(_db.appSettings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _put(String key, String value) =>
      _db.into(_db.appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  Future<SyncSettings?> settings() async {
    final repo = await _setting(SyncKeys.repo), token = await _setting(SyncKeys.token);
    if (repo == null || token == null || repo.isEmpty || token.isEmpty) return null;
    return (repo: repo, token: token, lastAt: DateTime.tryParse(await _setting(SyncKeys.lastAt) ?? '')?.toLocal());
  }

  Future<void> save(String repo, String token) async {
    await _put(SyncKeys.repo, repo.trim());
    await _put(SyncKeys.token, token.trim());
    // مستودع جديد: لا نعتمد على ما رُفع أو قُرئ من المستودع السابق.
    await (_db.delete(_db.appSettings)..where((s) => s.key.isIn([SyncKeys.pushedSig, SyncKeys.seen]))).go();
  }

  Future<void> clear() =>
      (_db.delete(_db.appSettings)..where(
            (s) => s.key.isIn([SyncKeys.repo, SyncKeys.token, SyncKeys.lastAt, SyncKeys.pushedSig, SyncKeys.seen]),
          ))
          .go();

  Map<String, String> _headers(String token, {bool raw = false}) => {
    'Authorization': 'Bearer $token',
    'Accept': raw ? 'application/vnd.github.raw+json' : 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  Never _fail(http.Response r) => throw SyncException(switch (r.statusCode) {
    401 => 'الرمز غير صالح أو انتهت صلاحيته.',
    403 => 'الرمز لا يملك صلاحية الكتابة على هذا المستودع.',
    404 => 'المستودع غير موجود، أو الرمز لا يصل إليه.',
    _ => 'رد GitHub برمز ${r.statusCode}.',
  });

  Future<SyncResult> run() async {
    final s = await settings();
    if (s == null) throw const SyncException('المزامنة غير مفعّلة.');
    final up = await _push(s);
    // جهاز ابنٍ لا يحتاج بيانات غيره: يرفع فقط. يقرأ الملفات جهاز فيه حساب لأحد الوالدين.
    final device = await _log.deviceId();
    final parentHere =
        await (_db.select(_db.learners)..where(
              (l) =>
                  l.isParent.equals(true) &
                  l.archived.equals(false) &
                  (l.homeDeviceId.isNull() | l.homeDeviceId.equals(device)),
            ))
            .get();
    final down = parentHere.isEmpty ? 0 : await _pull(s);
    await _put(SyncKeys.lastAt, DateTime.now().toUtc().toIso8601String());
    return (up: up, down: down);
  }

  /// يرفع ملف هذا الجهاز إن تغيّر منذ آخر رفع. يعيد عدد الأحداث في الملف (0 إن لم يُرفع).
  Future<int> _push(SyncSettings s) async {
    final device = await _log.deviceId();
    final learners = await (_db.select(
      _db.learners,
    )..where((l) => l.homeDeviceId.isNull() | l.homeDeviceId.equals(device))).get();
    final events = await (_db.select(_db.events)..where((e) => e.deviceId.equals(device))).get();
    final body = {
      'format': fileFormat,
      'version': 1,
      'deviceId': device,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'learners': [
        for (final l in learners)
          {
            'id': l.id,
            'name': l.name,
            'avatar': l.avatar,
            'isParent': l.isParent,
            'archived': l.archived,
            'createdAt': l.createdAt.toUtc().toIso8601String(),
          },
      ],
      'events': [
        for (final e in events)
          {
            'id': e.id,
            'learnerId': e.learnerId,
            'type': e.type,
            'payload': e.payload,
            'createdAt': e.createdAt.toUtc().toIso8601String(),
          },
      ],
    };
    final sig =
        '${events.length}|${[for (final l in learners) '${l.id}:${l.name}:${l.avatar}:${l.isParent}:${l.archived}'].join(',')}';
    if (await _setting(SyncKeys.pushedSig) == sig) return 0;

    final path = '$_dir/$device.json.gz';
    final url = Uri.parse('$_api/repos/${s.repo}/contents/$path');
    final head = await _http.get(url, headers: _headers(s.token));
    String? sha;
    if (head.statusCode == 200) {
      sha = (jsonDecode(head.body) as Map<String, dynamic>)['sha'] as String?;
    } else if (head.statusCode != 404) {
      _fail(head);
    }
    final gz = GZipEncoder().encodeBytes(utf8.encode(jsonEncode(body)));
    final put = await _http.put(
      url,
      headers: {..._headers(s.token), 'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': 'talaqa: ${learners.map((l) => l.name).join('، ')} (${events.length})',
        'content': base64Encode(gz),
        'sha': ?sha,
      }),
    );
    if (put.statusCode != 200 && put.statusCode != 201) _fail(put);
    await _put(SyncKeys.pushedSig, sig);
    return events.length;
  }

  /// يقرأ ملفات الأجهزة الأخرى التي تغيّرت ويضيف الجديد منها. يعيد عدد الأحداث الجديدة.
  Future<int> _pull(SyncSettings s) async {
    final device = await _log.deviceId();
    final list = await _http.get(Uri.parse('$_api/repos/${s.repo}/contents/$_dir'), headers: _headers(s.token));
    if (list.statusCode == 404) return 0; // لا ملفات بعد
    if (list.statusCode != 200) _fail(list);
    final seen = Map<String, String>.from(jsonDecode(await _setting(SyncKeys.seen) ?? '{}') as Map);
    var added = 0;
    for (final f in (jsonDecode(list.body) as List).cast<Map<String, dynamic>>()) {
      final name = f['name'] as String, sha = f['sha'] as String;
      if (!name.endsWith('.json.gz') || name == '$device.json.gz' || seen[name] == sha) continue;
      final r = await _http.get(
        Uri.parse('$_api/repos/${s.repo}/contents/$_dir/$name'),
        headers: _headers(s.token, raw: true),
      );
      if (r.statusCode != 200) _fail(r);
      final j = jsonDecode(utf8.decode(GZipDecoder().decodeBytes(r.bodyBytes))) as Map<String, dynamic>;
      if (j['format'] != fileFormat) continue;
      added += await _merge(j);
      seen[name] = sha;
    }
    await _put(SyncKeys.seen, jsonEncode(seen));
    return added;
  }

  Future<int> _merge(Map<String, dynamic> j) => _db.transaction(() async {
    final from = j['deviceId'] as String;
    final mine = await _log.deviceId();
    for (final l in (j['learners'] as List).cast<Map<String, dynamic>>()) {
      final id = l['id'] as String;
      final existing = await (_db.select(_db.learners)..where((x) => x.id.equals(id))).getSingleOrNull();
      // حساب هذا الجهاز لا يُغيَّر من ملف جهاز آخر.
      if (existing != null && (existing.homeDeviceId == null || existing.homeDeviceId == mine)) continue;
      final row = LearnersCompanion(
        name: Value(l['name'] as String),
        avatar: Value(l['avatar'] as String?),
        isParent: Value(l['isParent'] as bool? ?? false),
        archived: Value(l['archived'] as bool? ?? false),
        homeDeviceId: Value(from),
      );
      if (existing == null) {
        await _db
            .into(_db.learners)
            .insert(row.copyWith(id: Value(id), createdAt: Value(DateTime.parse(l['createdAt'] as String))));
      } else {
        await (_db.update(_db.learners)..where((x) => x.id.equals(id))).write(row);
      }
    }
    Future<int> count() async {
      final c = _db.events.id.count();
      return (await (_db.selectOnly(_db.events)..addColumns([c])).getSingle()).read(c) ?? 0;
    }

    final before = await count();
    for (final e in (j['events'] as List).cast<Map<String, dynamic>>()) {
      await _db
          .into(_db.events)
          .insert(
            EventsCompanion.insert(
              id: e['id'] as String,
              learnerId: e['learnerId'] as String,
              type: e['type'] as String,
              payload: e['payload'] as String,
              createdAt: DateTime.parse(e['createdAt'] as String),
              deviceId: from,
              syncedAt: Value(DateTime.now().toUtc()),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    return await count() - before;
  });
}

final githubSyncProvider = Provider<GitHubSync>(
  (ref) => GitHubSync(ref.watch(databaseProvider), ref.watch(eventLogProvider)),
);

final syncSettingsProvider = FutureProvider<SyncSettings?>((ref) => ref.watch(githubSyncProvider).settings());

DateTime? _lastAuto;

/// مزامنة صامتة عند فتح التطبيق وبعد كل جلسة، مرة كل دقيقتين على الأكثر.
/// بلا إنترنت أو بلا إعداد لا يحدث شيء، والخطأ يظهر في لوحة الوالدين عند «زامن الآن».
Future<void> autoSync(WidgetRef ref) async {
  final now = DateTime.now();
  if (_lastAuto != null && now.difference(_lastAuto!) < const Duration(minutes: 2)) return;
  _lastAuto = now;
  final sync = ref.read(githubSyncProvider);
  if (await sync.settings() == null) return;
  try {
    final r = await sync.run();
    if (r.down > 0) ref.invalidate(allProfilesProvider);
    ref.invalidate(syncSettingsProvider);
  } catch (_) {
    // بلا اتصال: تُعاد المحاولة لاحقاً.
  }
}
