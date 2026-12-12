// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnersTable extends Learners
    with TableInfo<$LearnersTable, LearnerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeLangMeta = const VerificationMeta(
    'nativeLang',
  );
  @override
  late final GeneratedColumn<String> nativeLang = GeneratedColumn<String>(
    'native_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ar'),
  );
  static const VerificationMeta _startLevelMeta = const VerificationMeta(
    'startLevel',
  );
  @override
  late final GeneratedColumn<String> startLevel = GeneratedColumn<String>(
    'start_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyMinutesMeta = const VerificationMeta(
    'dailyMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyMinutes = GeneratedColumn<int>(
    'daily_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionTimeMeta = const VerificationMeta(
    'sessionTime',
  );
  @override
  late final GeneratedColumn<String> sessionTime = GeneratedColumn<String>(
    'session_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nativeLang,
    startLevel,
    dailyMinutes,
    sessionTime,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learners';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('native_lang')) {
      context.handle(
        _nativeLangMeta,
        nativeLang.isAcceptableOrUnknown(data['native_lang']!, _nativeLangMeta),
      );
    }
    if (data.containsKey('start_level')) {
      context.handle(
        _startLevelMeta,
        startLevel.isAcceptableOrUnknown(data['start_level']!, _startLevelMeta),
      );
    }
    if (data.containsKey('daily_minutes')) {
      context.handle(
        _dailyMinutesMeta,
        dailyMinutes.isAcceptableOrUnknown(
          data['daily_minutes']!,
          _dailyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('session_time')) {
      context.handle(
        _sessionTimeMeta,
        sessionTime.isAcceptableOrUnknown(
          data['session_time']!,
          _sessionTimeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LearnerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nativeLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_lang'],
      )!,
      startLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_level'],
      ),
      dailyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minutes'],
      ),
      sessionTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LearnersTable createAlias(String alias) {
    return $LearnersTable(attachedDatabase, alias);
  }
}

class LearnerRow extends DataClass implements Insertable<LearnerRow> {
  final String id;
  final String name;
  final String nativeLang;
  final String? startLevel;
  final int? dailyMinutes;

  /// موعد الجلسة الثابت بصيغة HH:mm.
  final String? sessionTime;
  final DateTime createdAt;
  const LearnerRow({
    required this.id,
    required this.name,
    required this.nativeLang,
    this.startLevel,
    this.dailyMinutes,
    this.sessionTime,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['native_lang'] = Variable<String>(nativeLang);
    if (!nullToAbsent || startLevel != null) {
      map['start_level'] = Variable<String>(startLevel);
    }
    if (!nullToAbsent || dailyMinutes != null) {
      map['daily_minutes'] = Variable<int>(dailyMinutes);
    }
    if (!nullToAbsent || sessionTime != null) {
      map['session_time'] = Variable<String>(sessionTime);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LearnersCompanion toCompanion(bool nullToAbsent) {
    return LearnersCompanion(
      id: Value(id),
      name: Value(name),
      nativeLang: Value(nativeLang),
      startLevel: startLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(startLevel),
      dailyMinutes: dailyMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyMinutes),
      sessionTime: sessionTime == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionTime),
      createdAt: Value(createdAt),
    );
  }

  factory LearnerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nativeLang: serializer.fromJson<String>(json['nativeLang']),
      startLevel: serializer.fromJson<String?>(json['startLevel']),
      dailyMinutes: serializer.fromJson<int?>(json['dailyMinutes']),
      sessionTime: serializer.fromJson<String?>(json['sessionTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nativeLang': serializer.toJson<String>(nativeLang),
      'startLevel': serializer.toJson<String?>(startLevel),
      'dailyMinutes': serializer.toJson<int?>(dailyMinutes),
      'sessionTime': serializer.toJson<String?>(sessionTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LearnerRow copyWith({
    String? id,
    String? name,
    String? nativeLang,
    Value<String?> startLevel = const Value.absent(),
    Value<int?> dailyMinutes = const Value.absent(),
    Value<String?> sessionTime = const Value.absent(),
    DateTime? createdAt,
  }) => LearnerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    nativeLang: nativeLang ?? this.nativeLang,
    startLevel: startLevel.present ? startLevel.value : this.startLevel,
    dailyMinutes: dailyMinutes.present ? dailyMinutes.value : this.dailyMinutes,
    sessionTime: sessionTime.present ? sessionTime.value : this.sessionTime,
    createdAt: createdAt ?? this.createdAt,
  );
  LearnerRow copyWithCompanion(LearnersCompanion data) {
    return LearnerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nativeLang: data.nativeLang.present
          ? data.nativeLang.value
          : this.nativeLang,
      startLevel: data.startLevel.present
          ? data.startLevel.value
          : this.startLevel,
      dailyMinutes: data.dailyMinutes.present
          ? data.dailyMinutes.value
          : this.dailyMinutes,
      sessionTime: data.sessionTime.present
          ? data.sessionTime.value
          : this.sessionTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('startLevel: $startLevel, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('sessionTime: $sessionTime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nativeLang,
    startLevel,
    dailyMinutes,
    sessionTime,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.nativeLang == this.nativeLang &&
          other.startLevel == this.startLevel &&
          other.dailyMinutes == this.dailyMinutes &&
          other.sessionTime == this.sessionTime &&
          other.createdAt == this.createdAt);
}

class LearnersCompanion extends UpdateCompanion<LearnerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> nativeLang;
  final Value<String?> startLevel;
  final Value<int?> dailyMinutes;
  final Value<String?> sessionTime;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LearnersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nativeLang = const Value.absent(),
    this.startLevel = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.sessionTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnersCompanion.insert({
    required String id,
    required String name,
    this.nativeLang = const Value.absent(),
    this.startLevel = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.sessionTime = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<LearnerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nativeLang,
    Expression<String>? startLevel,
    Expression<int>? dailyMinutes,
    Expression<String>? sessionTime,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nativeLang != null) 'native_lang': nativeLang,
      if (startLevel != null) 'start_level': startLevel,
      if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
      if (sessionTime != null) 'session_time': sessionTime,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? nativeLang,
    Value<String?>? startLevel,
    Value<int?>? dailyMinutes,
    Value<String?>? sessionTime,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LearnersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nativeLang: nativeLang ?? this.nativeLang,
      startLevel: startLevel ?? this.startLevel,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      sessionTime: sessionTime ?? this.sessionTime,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nativeLang.present) {
      map['native_lang'] = Variable<String>(nativeLang.value);
    }
    if (startLevel.present) {
      map['start_level'] = Variable<String>(startLevel.value);
    }
    if (dailyMinutes.present) {
      map['daily_minutes'] = Variable<int>(dailyMinutes.value);
    }
    if (sessionTime.present) {
      map['session_time'] = Variable<String>(sessionTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('startLevel: $startLevel, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('sessionTime: $sessionTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    type,
    payload,
    createdAt,
    deviceId,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String id;
  final String learnerId;
  final String type;

  /// JSON.
  final String payload;
  final DateTime createdAt;
  final String deviceId;

  /// الحقل الوحيد المسموح بتحديثه، للمزامنة لاحقاً.
  final DateTime? syncedAt;
  const EventRow({
    required this.id,
    required this.learnerId,
    required this.type,
    required this.payload,
    required this.createdAt,
    required this.deviceId,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['type'] = Variable<String>(type);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      type: Value(type),
      payload: Value(payload),
      createdAt: Value(createdAt),
      deviceId: Value(deviceId),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      type: serializer.fromJson<String>(json['type']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'type': serializer.toJson<String>(type),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deviceId': serializer.toJson<String>(deviceId),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  EventRow copyWith({
    String? id,
    String? learnerId,
    String? type,
    String? payload,
    DateTime? createdAt,
    String? deviceId,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => EventRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    type: type ?? this.type,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    deviceId: deviceId ?? this.deviceId,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, learnerId, type, payload, createdAt, deviceId, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.deviceId == this.deviceId &&
          other.syncedAt == this.syncedAt);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> type;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<String> deviceId;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String learnerId,
    required String type,
    required String payload,
    required DateTime createdAt,
    required String deviceId,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       type = Value(type),
       payload = Value(payload),
       createdAt = Value(createdAt),
       deviceId = Value(deviceId);
  static Insertable<EventRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<String>? deviceId,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (deviceId != null) 'device_id': deviceId,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? type,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<String>? deviceId,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      deviceId: deviceId ?? this.deviceId,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordingsTable extends Recordings
    with TableInfo<$RecordingsTable, RecordingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _contextTypeMeta = const VerificationMeta(
    'contextType',
  );
  @override
  late final GeneratedColumn<String> contextType = GeneratedColumn<String>(
    'context_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contextIdMeta = const VerificationMeta(
    'contextId',
  );
  @override
  late final GeneratedColumn<String> contextId = GeneratedColumn<String>(
    'context_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  @override
  late final GeneratedColumn<String> codec = GeneratedColumn<String>(
    'codec',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<double> durationSec = GeneratedColumn<double>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    contextType,
    contextId,
    filePath,
    codec,
    durationSec,
    deviceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('context_type')) {
      context.handle(
        _contextTypeMeta,
        contextType.isAcceptableOrUnknown(
          data['context_type']!,
          _contextTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contextTypeMeta);
    }
    if (data.containsKey('context_id')) {
      context.handle(
        _contextIdMeta,
        contextId.isAcceptableOrUnknown(data['context_id']!, _contextIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contextIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('codec')) {
      context.handle(
        _codecMeta,
        codec.isAcceptableOrUnknown(data['codec']!, _codecMeta),
      );
    } else if (isInserting) {
      context.missing(_codecMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      contextType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_type'],
      )!,
      contextId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      codec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_sec'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecordingsTable createAlias(String alias) {
    return $RecordingsTable(attachedDatabase, alias);
  }
}

class RecordingRow extends DataClass implements Insertable<RecordingRow> {
  final String id;
  final String learnerId;

  /// shadowing, task, conversation, checkpoint
  final String contextType;
  final String contextId;

  /// مسار نسبي داخل مجلد بيانات التطبيق، حتى ينتقل مع النسخة الاحتياطية.
  final String filePath;
  final String codec;
  final double durationSec;
  final String deviceId;
  final DateTime createdAt;
  const RecordingRow({
    required this.id,
    required this.learnerId,
    required this.contextType,
    required this.contextId,
    required this.filePath,
    required this.codec,
    required this.durationSec,
    required this.deviceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['context_type'] = Variable<String>(contextType);
    map['context_id'] = Variable<String>(contextId);
    map['file_path'] = Variable<String>(filePath);
    map['codec'] = Variable<String>(codec);
    map['duration_sec'] = Variable<double>(durationSec);
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecordingsCompanion toCompanion(bool nullToAbsent) {
    return RecordingsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      contextType: Value(contextType),
      contextId: Value(contextId),
      filePath: Value(filePath),
      codec: Value(codec),
      durationSec: Value(durationSec),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
    );
  }

  factory RecordingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      contextType: serializer.fromJson<String>(json['contextType']),
      contextId: serializer.fromJson<String>(json['contextId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      codec: serializer.fromJson<String>(json['codec']),
      durationSec: serializer.fromJson<double>(json['durationSec']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'contextType': serializer.toJson<String>(contextType),
      'contextId': serializer.toJson<String>(contextId),
      'filePath': serializer.toJson<String>(filePath),
      'codec': serializer.toJson<String>(codec),
      'durationSec': serializer.toJson<double>(durationSec),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecordingRow copyWith({
    String? id,
    String? learnerId,
    String? contextType,
    String? contextId,
    String? filePath,
    String? codec,
    double? durationSec,
    String? deviceId,
    DateTime? createdAt,
  }) => RecordingRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    contextType: contextType ?? this.contextType,
    contextId: contextId ?? this.contextId,
    filePath: filePath ?? this.filePath,
    codec: codec ?? this.codec,
    durationSec: durationSec ?? this.durationSec,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
  );
  RecordingRow copyWithCompanion(RecordingsCompanion data) {
    return RecordingRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      contextType: data.contextType.present
          ? data.contextType.value
          : this.contextType,
      contextId: data.contextId.present ? data.contextId.value : this.contextId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      codec: data.codec.present ? data.codec.value : this.codec,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('contextType: $contextType, ')
          ..write('contextId: $contextId, ')
          ..write('filePath: $filePath, ')
          ..write('codec: $codec, ')
          ..write('durationSec: $durationSec, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    learnerId,
    contextType,
    contextId,
    filePath,
    codec,
    durationSec,
    deviceId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.contextType == this.contextType &&
          other.contextId == this.contextId &&
          other.filePath == this.filePath &&
          other.codec == this.codec &&
          other.durationSec == this.durationSec &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt);
}

class RecordingsCompanion extends UpdateCompanion<RecordingRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> contextType;
  final Value<String> contextId;
  final Value<String> filePath;
  final Value<String> codec;
  final Value<double> durationSec;
  final Value<String> deviceId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RecordingsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.contextType = const Value.absent(),
    this.contextId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.codec = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingsCompanion.insert({
    required String id,
    required String learnerId,
    required String contextType,
    required String contextId,
    required String filePath,
    required String codec,
    required double durationSec,
    required String deviceId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       contextType = Value(contextType),
       contextId = Value(contextId),
       filePath = Value(filePath),
       codec = Value(codec),
       durationSec = Value(durationSec),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt);
  static Insertable<RecordingRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? contextType,
    Expression<String>? contextId,
    Expression<String>? filePath,
    Expression<String>? codec,
    Expression<double>? durationSec,
    Expression<String>? deviceId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (contextType != null) 'context_type': contextType,
      if (contextId != null) 'context_id': contextId,
      if (filePath != null) 'file_path': filePath,
      if (codec != null) 'codec': codec,
      if (durationSec != null) 'duration_sec': durationSec,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? contextType,
    Value<String>? contextId,
    Value<String>? filePath,
    Value<String>? codec,
    Value<double>? durationSec,
    Value<String>? deviceId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return RecordingsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      contextType: contextType ?? this.contextType,
      contextId: contextId ?? this.contextId,
      filePath: filePath ?? this.filePath,
      codec: codec ?? this.codec,
      durationSec: durationSec ?? this.durationSec,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (contextType.present) {
      map['context_type'] = Variable<String>(contextType.value);
    }
    if (contextId.present) {
      map['context_id'] = Variable<String>(contextId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<double>(durationSec.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('contextType: $contextType, ')
          ..write('contextId: $contextId, ')
          ..write('filePath: $filePath, ')
          ..write('codec: $codec, ')
          ..write('durationSec: $durationSec, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordingDataTable extends RecordingData
    with TableInfo<$RecordingDataTable, RecordingDataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<String> recordingId = GeneratedColumn<String>(
    'recording_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recordings (id)',
    ),
  );
  static const VerificationMeta _wavMeta = const VerificationMeta('wav');
  @override
  late final GeneratedColumn<Uint8List> wav = GeneratedColumn<Uint8List>(
    'wav',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [recordingId, wav, transcript, engine];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recording_data';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingDataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingIdMeta);
    }
    if (data.containsKey('wav')) {
      context.handle(
        _wavMeta,
        wav.isAcceptableOrUnknown(data['wav']!, _wavMeta),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    } else if (isInserting) {
      context.missing(_engineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordingId};
  @override
  RecordingDataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingDataRow(
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recording_id'],
      )!,
      wav: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}wav'],
      ),
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      ),
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
    );
  }

  @override
  $RecordingDataTable createAlias(String alias) {
    return $RecordingDataTable(attachedDatabase, alias);
  }
}

class RecordingDataRow extends DataClass
    implements Insertable<RecordingDataRow> {
  final String recordingId;

  /// WAV أحادي 16 كيلوهرتز؛ فارغ إن رفض المتصفح الميكروفون واكتفينا بالتعرّف.
  final Uint8List? wav;

  /// ما سمعه محرك التعرّف، كما هو.
  final String? transcript;

  /// web_speech أو whisper أو none.
  final String engine;
  const RecordingDataRow({
    required this.recordingId,
    this.wav,
    this.transcript,
    required this.engine,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recording_id'] = Variable<String>(recordingId);
    if (!nullToAbsent || wav != null) {
      map['wav'] = Variable<Uint8List>(wav);
    }
    if (!nullToAbsent || transcript != null) {
      map['transcript'] = Variable<String>(transcript);
    }
    map['engine'] = Variable<String>(engine);
    return map;
  }

  RecordingDataCompanion toCompanion(bool nullToAbsent) {
    return RecordingDataCompanion(
      recordingId: Value(recordingId),
      wav: wav == null && nullToAbsent ? const Value.absent() : Value(wav),
      transcript: transcript == null && nullToAbsent
          ? const Value.absent()
          : Value(transcript),
      engine: Value(engine),
    );
  }

  factory RecordingDataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingDataRow(
      recordingId: serializer.fromJson<String>(json['recordingId']),
      wav: serializer.fromJson<Uint8List?>(json['wav']),
      transcript: serializer.fromJson<String?>(json['transcript']),
      engine: serializer.fromJson<String>(json['engine']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordingId': serializer.toJson<String>(recordingId),
      'wav': serializer.toJson<Uint8List?>(wav),
      'transcript': serializer.toJson<String?>(transcript),
      'engine': serializer.toJson<String>(engine),
    };
  }

  RecordingDataRow copyWith({
    String? recordingId,
    Value<Uint8List?> wav = const Value.absent(),
    Value<String?> transcript = const Value.absent(),
    String? engine,
  }) => RecordingDataRow(
    recordingId: recordingId ?? this.recordingId,
    wav: wav.present ? wav.value : this.wav,
    transcript: transcript.present ? transcript.value : this.transcript,
    engine: engine ?? this.engine,
  );
  RecordingDataRow copyWithCompanion(RecordingDataCompanion data) {
    return RecordingDataRow(
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      wav: data.wav.present ? data.wav.value : this.wav,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      engine: data.engine.present ? data.engine.value : this.engine,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingDataRow(')
          ..write('recordingId: $recordingId, ')
          ..write('wav: $wav, ')
          ..write('transcript: $transcript, ')
          ..write('engine: $engine')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    recordingId,
    $driftBlobEquality.hash(wav),
    transcript,
    engine,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingDataRow &&
          other.recordingId == this.recordingId &&
          $driftBlobEquality.equals(other.wav, this.wav) &&
          other.transcript == this.transcript &&
          other.engine == this.engine);
}

class RecordingDataCompanion extends UpdateCompanion<RecordingDataRow> {
  final Value<String> recordingId;
  final Value<Uint8List?> wav;
  final Value<String?> transcript;
  final Value<String> engine;
  final Value<int> rowid;
  const RecordingDataCompanion({
    this.recordingId = const Value.absent(),
    this.wav = const Value.absent(),
    this.transcript = const Value.absent(),
    this.engine = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingDataCompanion.insert({
    required String recordingId,
    this.wav = const Value.absent(),
    this.transcript = const Value.absent(),
    required String engine,
    this.rowid = const Value.absent(),
  }) : recordingId = Value(recordingId),
       engine = Value(engine);
  static Insertable<RecordingDataRow> custom({
    Expression<String>? recordingId,
    Expression<Uint8List>? wav,
    Expression<String>? transcript,
    Expression<String>? engine,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordingId != null) 'recording_id': recordingId,
      if (wav != null) 'wav': wav,
      if (transcript != null) 'transcript': transcript,
      if (engine != null) 'engine': engine,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingDataCompanion copyWith({
    Value<String>? recordingId,
    Value<Uint8List?>? wav,
    Value<String?>? transcript,
    Value<String>? engine,
    Value<int>? rowid,
  }) {
    return RecordingDataCompanion(
      recordingId: recordingId ?? this.recordingId,
      wav: wav ?? this.wav,
      transcript: transcript ?? this.transcript,
      engine: engine ?? this.engine,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordingId.present) {
      map['recording_id'] = Variable<String>(recordingId.value);
    }
    if (wav.present) {
      map['wav'] = Variable<Uint8List>(wav.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingDataCompanion(')
          ..write('recordingId: $recordingId, ')
          ..write('wav: $wav, ')
          ..write('transcript: $transcript, ')
          ..write('engine: $engine, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionProgressTable extends SessionProgress
    with TableInfo<$SessionProgressTable, SessionProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta(
    'stepIndex',
  );
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepElapsedSecMeta = const VerificationMeta(
    'stepElapsedSec',
  );
  @override
  late final GeneratedColumn<int> stepElapsedSec = GeneratedColumn<int>(
    'step_elapsed_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalElapsedSecMeta = const VerificationMeta(
    'totalElapsedSec',
  );
  @override
  late final GeneratedColumn<int> totalElapsedSec = GeneratedColumn<int>(
    'total_elapsed_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    learnerId,
    unitId,
    lessonId,
    mode,
    stepIndex,
    stepElapsedSec,
    totalElapsedSec,
    status,
    startedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('step_index')) {
      context.handle(
        _stepIndexMeta,
        stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIndexMeta);
    }
    if (data.containsKey('step_elapsed_sec')) {
      context.handle(
        _stepElapsedSecMeta,
        stepElapsedSec.isAcceptableOrUnknown(
          data['step_elapsed_sec']!,
          _stepElapsedSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stepElapsedSecMeta);
    }
    if (data.containsKey('total_elapsed_sec')) {
      context.handle(
        _totalElapsedSecMeta,
        totalElapsedSec.isAcceptableOrUnknown(
          data['total_elapsed_sec']!,
          _totalElapsedSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalElapsedSecMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  SessionProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionProgressRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      stepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_index'],
      )!,
      stepElapsedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_elapsed_sec'],
      )!,
      totalElapsedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_elapsed_sec'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SessionProgressTable createAlias(String alias) {
    return $SessionProgressTable(attachedDatabase, alias);
  }
}

class SessionProgressRow extends DataClass
    implements Insertable<SessionProgressRow> {
  final String sessionId;
  final String learnerId;
  final String unitId;
  final String lessonId;

  /// full, minimum
  final String mode;
  final int stepIndex;
  final int stepElapsedSec;
  final int totalElapsedSec;

  /// active, completed
  final String status;
  final DateTime startedAt;
  final DateTime updatedAt;
  const SessionProgressRow({
    required this.sessionId,
    required this.learnerId,
    required this.unitId,
    required this.lessonId,
    required this.mode,
    required this.stepIndex,
    required this.stepElapsedSec,
    required this.totalElapsedSec,
    required this.status,
    required this.startedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['learner_id'] = Variable<String>(learnerId);
    map['unit_id'] = Variable<String>(unitId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['mode'] = Variable<String>(mode);
    map['step_index'] = Variable<int>(stepIndex);
    map['step_elapsed_sec'] = Variable<int>(stepElapsedSec);
    map['total_elapsed_sec'] = Variable<int>(totalElapsedSec);
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SessionProgressCompanion toCompanion(bool nullToAbsent) {
    return SessionProgressCompanion(
      sessionId: Value(sessionId),
      learnerId: Value(learnerId),
      unitId: Value(unitId),
      lessonId: Value(lessonId),
      mode: Value(mode),
      stepIndex: Value(stepIndex),
      stepElapsedSec: Value(stepElapsedSec),
      totalElapsedSec: Value(totalElapsedSec),
      status: Value(status),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SessionProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionProgressRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      mode: serializer.fromJson<String>(json['mode']),
      stepIndex: serializer.fromJson<int>(json['stepIndex']),
      stepElapsedSec: serializer.fromJson<int>(json['stepElapsedSec']),
      totalElapsedSec: serializer.fromJson<int>(json['totalElapsedSec']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'learnerId': serializer.toJson<String>(learnerId),
      'unitId': serializer.toJson<String>(unitId),
      'lessonId': serializer.toJson<String>(lessonId),
      'mode': serializer.toJson<String>(mode),
      'stepIndex': serializer.toJson<int>(stepIndex),
      'stepElapsedSec': serializer.toJson<int>(stepElapsedSec),
      'totalElapsedSec': serializer.toJson<int>(totalElapsedSec),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SessionProgressRow copyWith({
    String? sessionId,
    String? learnerId,
    String? unitId,
    String? lessonId,
    String? mode,
    int? stepIndex,
    int? stepElapsedSec,
    int? totalElapsedSec,
    String? status,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) => SessionProgressRow(
    sessionId: sessionId ?? this.sessionId,
    learnerId: learnerId ?? this.learnerId,
    unitId: unitId ?? this.unitId,
    lessonId: lessonId ?? this.lessonId,
    mode: mode ?? this.mode,
    stepIndex: stepIndex ?? this.stepIndex,
    stepElapsedSec: stepElapsedSec ?? this.stepElapsedSec,
    totalElapsedSec: totalElapsedSec ?? this.totalElapsedSec,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SessionProgressRow copyWithCompanion(SessionProgressCompanion data) {
    return SessionProgressRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      mode: data.mode.present ? data.mode.value : this.mode,
      stepIndex: data.stepIndex.present ? data.stepIndex.value : this.stepIndex,
      stepElapsedSec: data.stepElapsedSec.present
          ? data.stepElapsedSec.value
          : this.stepElapsedSec,
      totalElapsedSec: data.totalElapsedSec.present
          ? data.totalElapsedSec.value
          : this.totalElapsedSec,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionProgressRow(')
          ..write('sessionId: $sessionId, ')
          ..write('learnerId: $learnerId, ')
          ..write('unitId: $unitId, ')
          ..write('lessonId: $lessonId, ')
          ..write('mode: $mode, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('stepElapsedSec: $stepElapsedSec, ')
          ..write('totalElapsedSec: $totalElapsedSec, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    learnerId,
    unitId,
    lessonId,
    mode,
    stepIndex,
    stepElapsedSec,
    totalElapsedSec,
    status,
    startedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionProgressRow &&
          other.sessionId == this.sessionId &&
          other.learnerId == this.learnerId &&
          other.unitId == this.unitId &&
          other.lessonId == this.lessonId &&
          other.mode == this.mode &&
          other.stepIndex == this.stepIndex &&
          other.stepElapsedSec == this.stepElapsedSec &&
          other.totalElapsedSec == this.totalElapsedSec &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt);
}

class SessionProgressCompanion extends UpdateCompanion<SessionProgressRow> {
  final Value<String> sessionId;
  final Value<String> learnerId;
  final Value<String> unitId;
  final Value<String> lessonId;
  final Value<String> mode;
  final Value<int> stepIndex;
  final Value<int> stepElapsedSec;
  final Value<int> totalElapsedSec;
  final Value<String> status;
  final Value<DateTime> startedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SessionProgressCompanion({
    this.sessionId = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.mode = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.stepElapsedSec = const Value.absent(),
    this.totalElapsedSec = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionProgressCompanion.insert({
    required String sessionId,
    required String learnerId,
    required String unitId,
    required String lessonId,
    required String mode,
    required int stepIndex,
    required int stepElapsedSec,
    required int totalElapsedSec,
    required String status,
    required DateTime startedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       learnerId = Value(learnerId),
       unitId = Value(unitId),
       lessonId = Value(lessonId),
       mode = Value(mode),
       stepIndex = Value(stepIndex),
       stepElapsedSec = Value(stepElapsedSec),
       totalElapsedSec = Value(totalElapsedSec),
       status = Value(status),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<SessionProgressRow> custom({
    Expression<String>? sessionId,
    Expression<String>? learnerId,
    Expression<String>? unitId,
    Expression<String>? lessonId,
    Expression<String>? mode,
    Expression<int>? stepIndex,
    Expression<int>? stepElapsedSec,
    Expression<int>? totalElapsedSec,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (learnerId != null) 'learner_id': learnerId,
      if (unitId != null) 'unit_id': unitId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (mode != null) 'mode': mode,
      if (stepIndex != null) 'step_index': stepIndex,
      if (stepElapsedSec != null) 'step_elapsed_sec': stepElapsedSec,
      if (totalElapsedSec != null) 'total_elapsed_sec': totalElapsedSec,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionProgressCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? learnerId,
    Value<String>? unitId,
    Value<String>? lessonId,
    Value<String>? mode,
    Value<int>? stepIndex,
    Value<int>? stepElapsedSec,
    Value<int>? totalElapsedSec,
    Value<String>? status,
    Value<DateTime>? startedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SessionProgressCompanion(
      sessionId: sessionId ?? this.sessionId,
      learnerId: learnerId ?? this.learnerId,
      unitId: unitId ?? this.unitId,
      lessonId: lessonId ?? this.lessonId,
      mode: mode ?? this.mode,
      stepIndex: stepIndex ?? this.stepIndex,
      stepElapsedSec: stepElapsedSec ?? this.stepElapsedSec,
      totalElapsedSec: totalElapsedSec ?? this.totalElapsedSec,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (stepElapsedSec.present) {
      map['step_elapsed_sec'] = Variable<int>(stepElapsedSec.value);
    }
    if (totalElapsedSec.present) {
      map['total_elapsed_sec'] = Variable<int>(totalElapsedSec.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionProgressCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('learnerId: $learnerId, ')
          ..write('unitId: $unitId, ')
          ..write('lessonId: $lessonId, ')
          ..write('mode: $mode, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('stepElapsedSec: $stepElapsedSec, ')
          ..write('totalElapsedSec: $totalElapsedSec, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<DateTime> due = GeneratedColumn<DateTime>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'is_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_new" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    type,
    sourceType,
    sourceId,
    unitId,
    data,
    due,
    isNew,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('is_new')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['is_new']!, _isNewMeta),
      );
    } else if (isInserting) {
      context.missing(_isNewMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due'],
      )!,
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_new'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final String id;
  final String learnerId;

  /// recognize, produce, cloze, fix
  final String type;

  /// chunk, personal, error
  final String sourceType;
  final String sourceId;
  final String unitId;
  final String data;
  final DateTime due;
  final bool isNew;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CardRow({
    required this.id,
    required this.learnerId,
    required this.type,
    required this.sourceType,
    required this.sourceId,
    required this.unitId,
    required this.data,
    required this.due,
    required this.isNew,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['type'] = Variable<String>(type);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['unit_id'] = Variable<String>(unitId);
    map['data'] = Variable<String>(data);
    map['due'] = Variable<DateTime>(due);
    map['is_new'] = Variable<bool>(isNew);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      type: Value(type),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      unitId: Value(unitId),
      data: Value(data),
      due: Value(due),
      isNew: Value(isNew),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      type: serializer.fromJson<String>(json['type']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      data: serializer.fromJson<String>(json['data']),
      due: serializer.fromJson<DateTime>(json['due']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'type': serializer.toJson<String>(type),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'unitId': serializer.toJson<String>(unitId),
      'data': serializer.toJson<String>(data),
      'due': serializer.toJson<DateTime>(due),
      'isNew': serializer.toJson<bool>(isNew),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardRow copyWith({
    String? id,
    String? learnerId,
    String? type,
    String? sourceType,
    String? sourceId,
    String? unitId,
    String? data,
    DateTime? due,
    bool? isNew,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CardRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    type: type ?? this.type,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    unitId: unitId ?? this.unitId,
    data: data ?? this.data,
    due: due ?? this.due,
    isNew: isNew ?? this.isNew,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      type: data.type.present ? data.type.value : this.type,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      data: data.data.present ? data.data.value : this.data,
      due: data.due.present ? data.due.value : this.due,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('type: $type, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('unitId: $unitId, ')
          ..write('data: $data, ')
          ..write('due: $due, ')
          ..write('isNew: $isNew, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    learnerId,
    type,
    sourceType,
    sourceId,
    unitId,
    data,
    due,
    isNew,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.type == this.type &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.unitId == this.unitId &&
          other.data == this.data &&
          other.due == this.due &&
          other.isNew == this.isNew &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> type;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String> unitId;
  final Value<String> data;
  final Value<DateTime> due;
  final Value<bool> isNew;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.type = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.data = const Value.absent(),
    this.due = const Value.absent(),
    this.isNew = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String learnerId,
    required String type,
    required String sourceType,
    required String sourceId,
    required String unitId,
    required String data,
    required DateTime due,
    required bool isNew,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       type = Value(type),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       unitId = Value(unitId),
       data = Value(data),
       due = Value(due),
       isNew = Value(isNew),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CardRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? type,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? unitId,
    Expression<String>? data,
    Expression<DateTime>? due,
    Expression<bool>? isNew,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (type != null) 'type': type,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (unitId != null) 'unit_id': unitId,
      if (data != null) 'data': data,
      if (due != null) 'due': due,
      if (isNew != null) 'is_new': isNew,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? type,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<String>? unitId,
    Value<String>? data,
    Value<DateTime>? due,
    Value<bool>? isNew,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      type: type ?? this.type,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      unitId: unitId ?? this.unitId,
      data: data ?? this.data,
      due: due ?? this.due,
      isNew: isNew ?? this.isNew,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (due.present) {
      map['due'] = Variable<DateTime>(due.value);
    }
    if (isNew.present) {
      map['is_new'] = Variable<bool>(isNew.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('type: $type, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('unitId: $unitId, ')
          ..write('data: $data, ')
          ..write('due: $due, ')
          ..write('isNew: $isNew, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id)',
    ),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasNewMeta = const VerificationMeta('wasNew');
  @override
  late final GeneratedColumn<bool> wasNew = GeneratedColumn<bool>(
    'was_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_new" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    rating,
    reviewedAt,
    durationMs,
    wasNew,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('was_new')) {
      context.handle(
        _wasNewMeta,
        wasNew.isAcceptableOrUnknown(data['was_new']!, _wasNewMeta),
      );
    } else if (isInserting) {
      context.missing(_wasNewMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      wasNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_new'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final String id;
  final String cardId;

  /// 1 نسيت، 2 صعب، 3 جيد، 4 سهل
  final int rating;
  final DateTime reviewedAt;
  final int? durationMs;
  final bool wasNew;
  const ReviewLogRow({
    required this.id,
    required this.cardId,
    required this.rating,
    required this.reviewedAt,
    this.durationMs,
    required this.wasNew,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_id'] = Variable<String>(cardId);
    map['rating'] = Variable<int>(rating);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['was_new'] = Variable<bool>(wasNew);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      rating: Value(rating),
      reviewedAt: Value(reviewedAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      wasNew: Value(wasNew),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<String>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      rating: serializer.fromJson<int>(json['rating']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      wasNew: serializer.fromJson<bool>(json['wasNew']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardId': serializer.toJson<String>(cardId),
      'rating': serializer.toJson<int>(rating),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'durationMs': serializer.toJson<int?>(durationMs),
      'wasNew': serializer.toJson<bool>(wasNew),
    };
  }

  ReviewLogRow copyWith({
    String? id,
    String? cardId,
    int? rating,
    DateTime? reviewedAt,
    Value<int?> durationMs = const Value.absent(),
    bool? wasNew,
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    rating: rating ?? this.rating,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    wasNew: wasNew ?? this.wasNew,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      wasNew: data.wasNew.present ? data.wasNew.value : this.wasNew,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('wasNew: $wasNew')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, cardId, rating, reviewedAt, durationMs, wasNew);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.rating == this.rating &&
          other.reviewedAt == this.reviewedAt &&
          other.durationMs == this.durationMs &&
          other.wasNew == this.wasNew);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<String> id;
  final Value<String> cardId;
  final Value<int> rating;
  final Value<DateTime> reviewedAt;
  final Value<int?> durationMs;
  final Value<bool> wasNew;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.wasNew = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String id,
    required String cardId,
    required int rating,
    required DateTime reviewedAt,
    this.durationMs = const Value.absent(),
    required bool wasNew,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cardId = Value(cardId),
       rating = Value(rating),
       reviewedAt = Value(reviewedAt),
       wasNew = Value(wasNew);
  static Insertable<ReviewLogRow> custom({
    Expression<String>? id,
    Expression<String>? cardId,
    Expression<int>? rating,
    Expression<DateTime>? reviewedAt,
    Expression<int>? durationMs,
    Expression<bool>? wasNew,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (rating != null) 'rating': rating,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (wasNew != null) 'was_new': wasNew,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? cardId,
    Value<int>? rating,
    Value<DateTime>? reviewedAt,
    Value<int?>? durationMs,
    Value<bool>? wasNew,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      rating: rating ?? this.rating,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      durationMs: durationMs ?? this.durationMs,
      wasNew: wasNew ?? this.wasNew,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (wasNew.present) {
      map['was_new'] = Variable<bool>(wasNew.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('wasNew: $wasNew, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingEvaluationsTable extends PendingEvaluations
    with TableInfo<$PendingEvaluationsTable, PendingEvaluationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingEvaluationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptTextMeta = const VerificationMeta(
    'promptText',
  );
  @override
  late final GeneratedColumn<String> promptText = GeneratedColumn<String>(
    'prompt_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'result_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    role,
    sourceId,
    promptText,
    status,
    mode,
    resultJson,
    createdAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_evaluations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingEvaluationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('prompt_text')) {
      context.handle(
        _promptTextMeta,
        promptText.isAcceptableOrUnknown(data['prompt_text']!, _promptTextMeta),
      );
    } else if (isInserting) {
      context.missing(_promptTextMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('result_json')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['result_json']!, _resultJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingEvaluationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingEvaluationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      promptText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_text'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $PendingEvaluationsTable createAlias(String alias) {
    return $PendingEvaluationsTable(attachedDatabase, alias);
  }
}

class PendingEvaluationRow extends DataClass
    implements Insertable<PendingEvaluationRow> {
  final String id;

  /// evaluator, partner, drafter
  final String role;
  final String sourceId;
  final String promptText;

  /// pending, copied, done, failed
  final String status;

  /// manual, api
  final String mode;
  final String? resultJson;
  final DateTime createdAt;
  final DateTime? completedAt;
  const PendingEvaluationRow({
    required this.id,
    required this.role,
    required this.sourceId,
    required this.promptText,
    required this.status,
    required this.mode,
    this.resultJson,
    required this.createdAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['role'] = Variable<String>(role);
    map['source_id'] = Variable<String>(sourceId);
    map['prompt_text'] = Variable<String>(promptText);
    map['status'] = Variable<String>(status);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || resultJson != null) {
      map['result_json'] = Variable<String>(resultJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  PendingEvaluationsCompanion toCompanion(bool nullToAbsent) {
    return PendingEvaluationsCompanion(
      id: Value(id),
      role: Value(role),
      sourceId: Value(sourceId),
      promptText: Value(promptText),
      status: Value(status),
      mode: Value(mode),
      resultJson: resultJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultJson),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory PendingEvaluationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingEvaluationRow(
      id: serializer.fromJson<String>(json['id']),
      role: serializer.fromJson<String>(json['role']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      promptText: serializer.fromJson<String>(json['promptText']),
      status: serializer.fromJson<String>(json['status']),
      mode: serializer.fromJson<String>(json['mode']),
      resultJson: serializer.fromJson<String?>(json['resultJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'role': serializer.toJson<String>(role),
      'sourceId': serializer.toJson<String>(sourceId),
      'promptText': serializer.toJson<String>(promptText),
      'status': serializer.toJson<String>(status),
      'mode': serializer.toJson<String>(mode),
      'resultJson': serializer.toJson<String?>(resultJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  PendingEvaluationRow copyWith({
    String? id,
    String? role,
    String? sourceId,
    String? promptText,
    String? status,
    String? mode,
    Value<String?> resultJson = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => PendingEvaluationRow(
    id: id ?? this.id,
    role: role ?? this.role,
    sourceId: sourceId ?? this.sourceId,
    promptText: promptText ?? this.promptText,
    status: status ?? this.status,
    mode: mode ?? this.mode,
    resultJson: resultJson.present ? resultJson.value : this.resultJson,
    createdAt: createdAt ?? this.createdAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  PendingEvaluationRow copyWithCompanion(PendingEvaluationsCompanion data) {
    return PendingEvaluationRow(
      id: data.id.present ? data.id.value : this.id,
      role: data.role.present ? data.role.value : this.role,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      promptText: data.promptText.present
          ? data.promptText.value
          : this.promptText,
      status: data.status.present ? data.status.value : this.status,
      mode: data.mode.present ? data.mode.value : this.mode,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingEvaluationRow(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('sourceId: $sourceId, ')
          ..write('promptText: $promptText, ')
          ..write('status: $status, ')
          ..write('mode: $mode, ')
          ..write('resultJson: $resultJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    role,
    sourceId,
    promptText,
    status,
    mode,
    resultJson,
    createdAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingEvaluationRow &&
          other.id == this.id &&
          other.role == this.role &&
          other.sourceId == this.sourceId &&
          other.promptText == this.promptText &&
          other.status == this.status &&
          other.mode == this.mode &&
          other.resultJson == this.resultJson &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt);
}

class PendingEvaluationsCompanion
    extends UpdateCompanion<PendingEvaluationRow> {
  final Value<String> id;
  final Value<String> role;
  final Value<String> sourceId;
  final Value<String> promptText;
  final Value<String> status;
  final Value<String> mode;
  final Value<String?> resultJson;
  final Value<DateTime> createdAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const PendingEvaluationsCompanion({
    this.id = const Value.absent(),
    this.role = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.promptText = const Value.absent(),
    this.status = const Value.absent(),
    this.mode = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingEvaluationsCompanion.insert({
    required String id,
    required String role,
    required String sourceId,
    required String promptText,
    this.status = const Value.absent(),
    this.mode = const Value.absent(),
    this.resultJson = const Value.absent(),
    required DateTime createdAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       role = Value(role),
       sourceId = Value(sourceId),
       promptText = Value(promptText),
       createdAt = Value(createdAt);
  static Insertable<PendingEvaluationRow> custom({
    Expression<String>? id,
    Expression<String>? role,
    Expression<String>? sourceId,
    Expression<String>? promptText,
    Expression<String>? status,
    Expression<String>? mode,
    Expression<String>? resultJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (role != null) 'role': role,
      if (sourceId != null) 'source_id': sourceId,
      if (promptText != null) 'prompt_text': promptText,
      if (status != null) 'status': status,
      if (mode != null) 'mode': mode,
      if (resultJson != null) 'result_json': resultJson,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingEvaluationsCompanion copyWith({
    Value<String>? id,
    Value<String>? role,
    Value<String>? sourceId,
    Value<String>? promptText,
    Value<String>? status,
    Value<String>? mode,
    Value<String?>? resultJson,
    Value<DateTime>? createdAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return PendingEvaluationsCompanion(
      id: id ?? this.id,
      role: role ?? this.role,
      sourceId: sourceId ?? this.sourceId,
      promptText: promptText ?? this.promptText,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      resultJson: resultJson ?? this.resultJson,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (promptText.present) {
      map['prompt_text'] = Variable<String>(promptText.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingEvaluationsCompanion(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('sourceId: $sourceId, ')
          ..write('promptText: $promptText, ')
          ..write('status: $status, ')
          ..write('mode: $mode, ')
          ..write('resultJson: $resultJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetricSamplesTable extends MetricSamples
    with TableInfo<$MetricSamplesTable, MetricSampleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetricSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<String> recordingId = GeneratedColumn<String>(
    'recording_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recordings (id)',
    ),
  );
  static const VerificationMeta _metricKeyMeta = const VerificationMeta(
    'metricKey',
  );
  @override
  late final GeneratedColumn<String> metricKey = GeneratedColumn<String>(
    'metric_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawValueMeta = const VerificationMeta(
    'rawValue',
  );
  @override
  late final GeneratedColumn<double> rawValue = GeneratedColumn<double>(
    'raw_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelValueMeta = const VerificationMeta(
    'levelValue',
  );
  @override
  late final GeneratedColumn<double> levelValue = GeneratedColumn<double>(
    'level_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configVersionMeta = const VerificationMeta(
    'configVersion',
  );
  @override
  late final GeneratedColumn<String> configVersion = GeneratedColumn<String>(
    'config_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordingId,
    metricKey,
    rawValue,
    levelValue,
    configVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metric_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetricSampleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingIdMeta);
    }
    if (data.containsKey('metric_key')) {
      context.handle(
        _metricKeyMeta,
        metricKey.isAcceptableOrUnknown(data['metric_key']!, _metricKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_metricKeyMeta);
    }
    if (data.containsKey('raw_value')) {
      context.handle(
        _rawValueMeta,
        rawValue.isAcceptableOrUnknown(data['raw_value']!, _rawValueMeta),
      );
    } else if (isInserting) {
      context.missing(_rawValueMeta);
    }
    if (data.containsKey('level_value')) {
      context.handle(
        _levelValueMeta,
        levelValue.isAcceptableOrUnknown(data['level_value']!, _levelValueMeta),
      );
    } else if (isInserting) {
      context.missing(_levelValueMeta);
    }
    if (data.containsKey('config_version')) {
      context.handle(
        _configVersionMeta,
        configVersion.isAcceptableOrUnknown(
          data['config_version']!,
          _configVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MetricSampleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetricSampleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recording_id'],
      )!,
      metricKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_key'],
      )!,
      rawValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raw_value'],
      )!,
      levelValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}level_value'],
      )!,
      configVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_version'],
      )!,
    );
  }

  @override
  $MetricSamplesTable createAlias(String alias) {
    return $MetricSamplesTable(attachedDatabase, alias);
  }
}

class MetricSampleRow extends DataClass implements Insertable<MetricSampleRow> {
  final String id;
  final String recordingId;
  final String metricKey;
  final double rawValue;

  /// رقم المستوى m (الخطوة 1).
  final double levelValue;

  /// إصدار assessment.config.json الذي حُسب به.
  final String configVersion;
  const MetricSampleRow({
    required this.id,
    required this.recordingId,
    required this.metricKey,
    required this.rawValue,
    required this.levelValue,
    required this.configVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recording_id'] = Variable<String>(recordingId);
    map['metric_key'] = Variable<String>(metricKey);
    map['raw_value'] = Variable<double>(rawValue);
    map['level_value'] = Variable<double>(levelValue);
    map['config_version'] = Variable<String>(configVersion);
    return map;
  }

  MetricSamplesCompanion toCompanion(bool nullToAbsent) {
    return MetricSamplesCompanion(
      id: Value(id),
      recordingId: Value(recordingId),
      metricKey: Value(metricKey),
      rawValue: Value(rawValue),
      levelValue: Value(levelValue),
      configVersion: Value(configVersion),
    );
  }

  factory MetricSampleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetricSampleRow(
      id: serializer.fromJson<String>(json['id']),
      recordingId: serializer.fromJson<String>(json['recordingId']),
      metricKey: serializer.fromJson<String>(json['metricKey']),
      rawValue: serializer.fromJson<double>(json['rawValue']),
      levelValue: serializer.fromJson<double>(json['levelValue']),
      configVersion: serializer.fromJson<String>(json['configVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordingId': serializer.toJson<String>(recordingId),
      'metricKey': serializer.toJson<String>(metricKey),
      'rawValue': serializer.toJson<double>(rawValue),
      'levelValue': serializer.toJson<double>(levelValue),
      'configVersion': serializer.toJson<String>(configVersion),
    };
  }

  MetricSampleRow copyWith({
    String? id,
    String? recordingId,
    String? metricKey,
    double? rawValue,
    double? levelValue,
    String? configVersion,
  }) => MetricSampleRow(
    id: id ?? this.id,
    recordingId: recordingId ?? this.recordingId,
    metricKey: metricKey ?? this.metricKey,
    rawValue: rawValue ?? this.rawValue,
    levelValue: levelValue ?? this.levelValue,
    configVersion: configVersion ?? this.configVersion,
  );
  MetricSampleRow copyWithCompanion(MetricSamplesCompanion data) {
    return MetricSampleRow(
      id: data.id.present ? data.id.value : this.id,
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      metricKey: data.metricKey.present ? data.metricKey.value : this.metricKey,
      rawValue: data.rawValue.present ? data.rawValue.value : this.rawValue,
      levelValue: data.levelValue.present
          ? data.levelValue.value
          : this.levelValue,
      configVersion: data.configVersion.present
          ? data.configVersion.value
          : this.configVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetricSampleRow(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('metricKey: $metricKey, ')
          ..write('rawValue: $rawValue, ')
          ..write('levelValue: $levelValue, ')
          ..write('configVersion: $configVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordingId,
    metricKey,
    rawValue,
    levelValue,
    configVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetricSampleRow &&
          other.id == this.id &&
          other.recordingId == this.recordingId &&
          other.metricKey == this.metricKey &&
          other.rawValue == this.rawValue &&
          other.levelValue == this.levelValue &&
          other.configVersion == this.configVersion);
}

class MetricSamplesCompanion extends UpdateCompanion<MetricSampleRow> {
  final Value<String> id;
  final Value<String> recordingId;
  final Value<String> metricKey;
  final Value<double> rawValue;
  final Value<double> levelValue;
  final Value<String> configVersion;
  final Value<int> rowid;
  const MetricSamplesCompanion({
    this.id = const Value.absent(),
    this.recordingId = const Value.absent(),
    this.metricKey = const Value.absent(),
    this.rawValue = const Value.absent(),
    this.levelValue = const Value.absent(),
    this.configVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetricSamplesCompanion.insert({
    required String id,
    required String recordingId,
    required String metricKey,
    required double rawValue,
    required double levelValue,
    required String configVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordingId = Value(recordingId),
       metricKey = Value(metricKey),
       rawValue = Value(rawValue),
       levelValue = Value(levelValue),
       configVersion = Value(configVersion);
  static Insertable<MetricSampleRow> custom({
    Expression<String>? id,
    Expression<String>? recordingId,
    Expression<String>? metricKey,
    Expression<double>? rawValue,
    Expression<double>? levelValue,
    Expression<String>? configVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordingId != null) 'recording_id': recordingId,
      if (metricKey != null) 'metric_key': metricKey,
      if (rawValue != null) 'raw_value': rawValue,
      if (levelValue != null) 'level_value': levelValue,
      if (configVersion != null) 'config_version': configVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetricSamplesCompanion copyWith({
    Value<String>? id,
    Value<String>? recordingId,
    Value<String>? metricKey,
    Value<double>? rawValue,
    Value<double>? levelValue,
    Value<String>? configVersion,
    Value<int>? rowid,
  }) {
    return MetricSamplesCompanion(
      id: id ?? this.id,
      recordingId: recordingId ?? this.recordingId,
      metricKey: metricKey ?? this.metricKey,
      rawValue: rawValue ?? this.rawValue,
      levelValue: levelValue ?? this.levelValue,
      configVersion: configVersion ?? this.configVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordingId.present) {
      map['recording_id'] = Variable<String>(recordingId.value);
    }
    if (metricKey.present) {
      map['metric_key'] = Variable<String>(metricKey.value);
    }
    if (rawValue.present) {
      map['raw_value'] = Variable<double>(rawValue.value);
    }
    if (levelValue.present) {
      map['level_value'] = Variable<double>(levelValue.value);
    }
    if (configVersion.present) {
      map['config_version'] = Variable<String>(configVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetricSamplesCompanion(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('metricKey: $metricKey, ')
          ..write('rawValue: $rawValue, ')
          ..write('levelValue: $levelValue, ')
          ..write('configVersion: $configVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DimensionScoresTable extends DimensionScores
    with TableInfo<$DimensionScoresTable, DimensionScoreRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DimensionScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _dimensionMeta = const VerificationMeta(
    'dimension',
  );
  @override
  late final GeneratedColumn<String> dimension = GeneratedColumn<String>(
    'dimension',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionScoreMeta = const VerificationMeta(
    'sessionScore',
  );
  @override
  late final GeneratedColumn<double> sessionScore = GeneratedColumn<double>(
    'session_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiScoreMeta = const VerificationMeta(
    'aiScore',
  );
  @override
  late final GeneratedColumn<double> aiScore = GeneratedColumn<double>(
    'ai_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smoothedMeta = const VerificationMeta(
    'smoothed',
  );
  @override
  late final GeneratedColumn<double> smoothed = GeneratedColumn<double>(
    'smoothed',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _configVersionMeta = const VerificationMeta(
    'configVersion',
  );
  @override
  late final GeneratedColumn<String> configVersion = GeneratedColumn<String>(
    'config_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _computedAtMeta = const VerificationMeta(
    'computedAt',
  );
  @override
  late final GeneratedColumn<DateTime> computedAt = GeneratedColumn<DateTime>(
    'computed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    dimension,
    sessionScore,
    aiScore,
    smoothed,
    sampleCount,
    needsReview,
    configVersion,
    computedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dimension_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<DimensionScoreRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('dimension')) {
      context.handle(
        _dimensionMeta,
        dimension.isAcceptableOrUnknown(data['dimension']!, _dimensionMeta),
      );
    } else if (isInserting) {
      context.missing(_dimensionMeta);
    }
    if (data.containsKey('session_score')) {
      context.handle(
        _sessionScoreMeta,
        sessionScore.isAcceptableOrUnknown(
          data['session_score']!,
          _sessionScoreMeta,
        ),
      );
    }
    if (data.containsKey('ai_score')) {
      context.handle(
        _aiScoreMeta,
        aiScore.isAcceptableOrUnknown(data['ai_score']!, _aiScoreMeta),
      );
    }
    if (data.containsKey('smoothed')) {
      context.handle(
        _smoothedMeta,
        smoothed.isAcceptableOrUnknown(data['smoothed']!, _smoothedMeta),
      );
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sampleCountMeta);
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    if (data.containsKey('config_version')) {
      context.handle(
        _configVersionMeta,
        configVersion.isAcceptableOrUnknown(
          data['config_version']!,
          _configVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configVersionMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(
        _computedAtMeta,
        computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DimensionScoreRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DimensionScoreRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      dimension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimension'],
      )!,
      sessionScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}session_score'],
      ),
      aiScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ai_score'],
      ),
      smoothed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}smoothed'],
      ),
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      )!,
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
      configVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_version'],
      )!,
      computedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}computed_at'],
      )!,
    );
  }

  @override
  $DimensionScoresTable createAlias(String alias) {
    return $DimensionScoresTable(attachedDatabase, alias);
  }
}

class DimensionScoreRow extends DataClass
    implements Insertable<DimensionScoreRow> {
  final String id;
  final String learnerId;
  final String dimension;

  /// D (الخطوة 2)؛ فارغة إذا كان التسجيل بحاجة لمراجعة.
  final double? sessionScore;
  final double? aiScore;

  /// S (الخطوة 3).
  final double? smoothed;
  final int sampleCount;
  final bool needsReview;
  final String configVersion;
  final DateTime computedAt;
  const DimensionScoreRow({
    required this.id,
    required this.learnerId,
    required this.dimension,
    this.sessionScore,
    this.aiScore,
    this.smoothed,
    required this.sampleCount,
    required this.needsReview,
    required this.configVersion,
    required this.computedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['dimension'] = Variable<String>(dimension);
    if (!nullToAbsent || sessionScore != null) {
      map['session_score'] = Variable<double>(sessionScore);
    }
    if (!nullToAbsent || aiScore != null) {
      map['ai_score'] = Variable<double>(aiScore);
    }
    if (!nullToAbsent || smoothed != null) {
      map['smoothed'] = Variable<double>(smoothed);
    }
    map['sample_count'] = Variable<int>(sampleCount);
    map['needs_review'] = Variable<bool>(needsReview);
    map['config_version'] = Variable<String>(configVersion);
    map['computed_at'] = Variable<DateTime>(computedAt);
    return map;
  }

  DimensionScoresCompanion toCompanion(bool nullToAbsent) {
    return DimensionScoresCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      dimension: Value(dimension),
      sessionScore: sessionScore == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionScore),
      aiScore: aiScore == null && nullToAbsent
          ? const Value.absent()
          : Value(aiScore),
      smoothed: smoothed == null && nullToAbsent
          ? const Value.absent()
          : Value(smoothed),
      sampleCount: Value(sampleCount),
      needsReview: Value(needsReview),
      configVersion: Value(configVersion),
      computedAt: Value(computedAt),
    );
  }

  factory DimensionScoreRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DimensionScoreRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      dimension: serializer.fromJson<String>(json['dimension']),
      sessionScore: serializer.fromJson<double?>(json['sessionScore']),
      aiScore: serializer.fromJson<double?>(json['aiScore']),
      smoothed: serializer.fromJson<double?>(json['smoothed']),
      sampleCount: serializer.fromJson<int>(json['sampleCount']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
      configVersion: serializer.fromJson<String>(json['configVersion']),
      computedAt: serializer.fromJson<DateTime>(json['computedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'dimension': serializer.toJson<String>(dimension),
      'sessionScore': serializer.toJson<double?>(sessionScore),
      'aiScore': serializer.toJson<double?>(aiScore),
      'smoothed': serializer.toJson<double?>(smoothed),
      'sampleCount': serializer.toJson<int>(sampleCount),
      'needsReview': serializer.toJson<bool>(needsReview),
      'configVersion': serializer.toJson<String>(configVersion),
      'computedAt': serializer.toJson<DateTime>(computedAt),
    };
  }

  DimensionScoreRow copyWith({
    String? id,
    String? learnerId,
    String? dimension,
    Value<double?> sessionScore = const Value.absent(),
    Value<double?> aiScore = const Value.absent(),
    Value<double?> smoothed = const Value.absent(),
    int? sampleCount,
    bool? needsReview,
    String? configVersion,
    DateTime? computedAt,
  }) => DimensionScoreRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    dimension: dimension ?? this.dimension,
    sessionScore: sessionScore.present ? sessionScore.value : this.sessionScore,
    aiScore: aiScore.present ? aiScore.value : this.aiScore,
    smoothed: smoothed.present ? smoothed.value : this.smoothed,
    sampleCount: sampleCount ?? this.sampleCount,
    needsReview: needsReview ?? this.needsReview,
    configVersion: configVersion ?? this.configVersion,
    computedAt: computedAt ?? this.computedAt,
  );
  DimensionScoreRow copyWithCompanion(DimensionScoresCompanion data) {
    return DimensionScoreRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      dimension: data.dimension.present ? data.dimension.value : this.dimension,
      sessionScore: data.sessionScore.present
          ? data.sessionScore.value
          : this.sessionScore,
      aiScore: data.aiScore.present ? data.aiScore.value : this.aiScore,
      smoothed: data.smoothed.present ? data.smoothed.value : this.smoothed,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
      configVersion: data.configVersion.present
          ? data.configVersion.value
          : this.configVersion,
      computedAt: data.computedAt.present
          ? data.computedAt.value
          : this.computedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DimensionScoreRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('dimension: $dimension, ')
          ..write('sessionScore: $sessionScore, ')
          ..write('aiScore: $aiScore, ')
          ..write('smoothed: $smoothed, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('needsReview: $needsReview, ')
          ..write('configVersion: $configVersion, ')
          ..write('computedAt: $computedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    learnerId,
    dimension,
    sessionScore,
    aiScore,
    smoothed,
    sampleCount,
    needsReview,
    configVersion,
    computedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DimensionScoreRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.dimension == this.dimension &&
          other.sessionScore == this.sessionScore &&
          other.aiScore == this.aiScore &&
          other.smoothed == this.smoothed &&
          other.sampleCount == this.sampleCount &&
          other.needsReview == this.needsReview &&
          other.configVersion == this.configVersion &&
          other.computedAt == this.computedAt);
}

class DimensionScoresCompanion extends UpdateCompanion<DimensionScoreRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> dimension;
  final Value<double?> sessionScore;
  final Value<double?> aiScore;
  final Value<double?> smoothed;
  final Value<int> sampleCount;
  final Value<bool> needsReview;
  final Value<String> configVersion;
  final Value<DateTime> computedAt;
  final Value<int> rowid;
  const DimensionScoresCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.dimension = const Value.absent(),
    this.sessionScore = const Value.absent(),
    this.aiScore = const Value.absent(),
    this.smoothed = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.configVersion = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DimensionScoresCompanion.insert({
    required String id,
    required String learnerId,
    required String dimension,
    this.sessionScore = const Value.absent(),
    this.aiScore = const Value.absent(),
    this.smoothed = const Value.absent(),
    required int sampleCount,
    this.needsReview = const Value.absent(),
    required String configVersion,
    required DateTime computedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       dimension = Value(dimension),
       sampleCount = Value(sampleCount),
       configVersion = Value(configVersion),
       computedAt = Value(computedAt);
  static Insertable<DimensionScoreRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? dimension,
    Expression<double>? sessionScore,
    Expression<double>? aiScore,
    Expression<double>? smoothed,
    Expression<int>? sampleCount,
    Expression<bool>? needsReview,
    Expression<String>? configVersion,
    Expression<DateTime>? computedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (dimension != null) 'dimension': dimension,
      if (sessionScore != null) 'session_score': sessionScore,
      if (aiScore != null) 'ai_score': aiScore,
      if (smoothed != null) 'smoothed': smoothed,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (needsReview != null) 'needs_review': needsReview,
      if (configVersion != null) 'config_version': configVersion,
      if (computedAt != null) 'computed_at': computedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DimensionScoresCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? dimension,
    Value<double?>? sessionScore,
    Value<double?>? aiScore,
    Value<double?>? smoothed,
    Value<int>? sampleCount,
    Value<bool>? needsReview,
    Value<String>? configVersion,
    Value<DateTime>? computedAt,
    Value<int>? rowid,
  }) {
    return DimensionScoresCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      dimension: dimension ?? this.dimension,
      sessionScore: sessionScore ?? this.sessionScore,
      aiScore: aiScore ?? this.aiScore,
      smoothed: smoothed ?? this.smoothed,
      sampleCount: sampleCount ?? this.sampleCount,
      needsReview: needsReview ?? this.needsReview,
      configVersion: configVersion ?? this.configVersion,
      computedAt: computedAt ?? this.computedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (dimension.present) {
      map['dimension'] = Variable<String>(dimension.value);
    }
    if (sessionScore.present) {
      map['session_score'] = Variable<double>(sessionScore.value);
    }
    if (aiScore.present) {
      map['ai_score'] = Variable<double>(aiScore.value);
    }
    if (smoothed.present) {
      map['smoothed'] = Variable<double>(smoothed.value);
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (configVersion.present) {
      map['config_version'] = Variable<String>(configVersion.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<DateTime>(computedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DimensionScoresCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('dimension: $dimension, ')
          ..write('sessionScore: $sessionScore, ')
          ..write('aiScore: $aiScore, ')
          ..write('smoothed: $smoothed, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('needsReview: $needsReview, ')
          ..write('configVersion: $configVersion, ')
          ..write('computedAt: $computedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelSnapshotsTable extends LevelSnapshots
    with TableInfo<$LevelSnapshotsTable, LevelSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES learners (id)',
    ),
  );
  static const VerificationMeta _overallMeta = const VerificationMeta(
    'overall',
  );
  @override
  late final GeneratedColumn<double> overall = GeneratedColumn<double>(
    'overall',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shownMeta = const VerificationMeta('shown');
  @override
  late final GeneratedColumn<double> shown = GeneratedColumn<double>(
    'shown',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageCodeMeta = const VerificationMeta(
    'stageCode',
  );
  @override
  late final GeneratedColumn<String> stageCode = GeneratedColumn<String>(
    'stage_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressInStageMeta = const VerificationMeta(
    'progressInStage',
  );
  @override
  late final GeneratedColumn<double> progressInStage = GeneratedColumn<double>(
    'progress_in_stage',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weakestDimensionMeta = const VerificationMeta(
    'weakestDimension',
  );
  @override
  late final GeneratedColumn<String> weakestDimension = GeneratedColumn<String>(
    'weakest_dimension',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configVersionMeta = const VerificationMeta(
    'configVersion',
  );
  @override
  late final GeneratedColumn<String> configVersion = GeneratedColumn<String>(
    'config_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _computedAtMeta = const VerificationMeta(
    'computedAt',
  );
  @override
  late final GeneratedColumn<DateTime> computedAt = GeneratedColumn<DateTime>(
    'computed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    overall,
    shown,
    stageCode,
    progressInStage,
    confidence,
    weakestDimension,
    configVersion,
    computedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('overall')) {
      context.handle(
        _overallMeta,
        overall.isAcceptableOrUnknown(data['overall']!, _overallMeta),
      );
    } else if (isInserting) {
      context.missing(_overallMeta);
    }
    if (data.containsKey('shown')) {
      context.handle(
        _shownMeta,
        shown.isAcceptableOrUnknown(data['shown']!, _shownMeta),
      );
    } else if (isInserting) {
      context.missing(_shownMeta);
    }
    if (data.containsKey('stage_code')) {
      context.handle(
        _stageCodeMeta,
        stageCode.isAcceptableOrUnknown(data['stage_code']!, _stageCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_stageCodeMeta);
    }
    if (data.containsKey('progress_in_stage')) {
      context.handle(
        _progressInStageMeta,
        progressInStage.isAcceptableOrUnknown(
          data['progress_in_stage']!,
          _progressInStageMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('weakest_dimension')) {
      context.handle(
        _weakestDimensionMeta,
        weakestDimension.isAcceptableOrUnknown(
          data['weakest_dimension']!,
          _weakestDimensionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weakestDimensionMeta);
    }
    if (data.containsKey('config_version')) {
      context.handle(
        _configVersionMeta,
        configVersion.isAcceptableOrUnknown(
          data['config_version']!,
          _configVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configVersionMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(
        _computedAtMeta,
        computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LevelSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      overall: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}overall'],
      )!,
      shown: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shown'],
      )!,
      stageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage_code'],
      )!,
      progressInStage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress_in_stage'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      weakestDimension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weakest_dimension'],
      )!,
      configVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_version'],
      )!,
      computedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}computed_at'],
      )!,
    );
  }

  @override
  $LevelSnapshotsTable createAlias(String alias) {
    return $LevelSnapshotsTable(attachedDatabase, alias);
  }
}

class LevelSnapshotRow extends DataClass
    implements Insertable<LevelSnapshotRow> {
  final String id;
  final String learnerId;

  /// L (الخطوة 4).
  final double overall;
  final double shown;
  final String stageCode;
  final double? progressInStage;

  /// low, normal
  final String confidence;
  final String weakestDimension;
  final String configVersion;
  final DateTime computedAt;
  const LevelSnapshotRow({
    required this.id,
    required this.learnerId,
    required this.overall,
    required this.shown,
    required this.stageCode,
    this.progressInStage,
    required this.confidence,
    required this.weakestDimension,
    required this.configVersion,
    required this.computedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['overall'] = Variable<double>(overall);
    map['shown'] = Variable<double>(shown);
    map['stage_code'] = Variable<String>(stageCode);
    if (!nullToAbsent || progressInStage != null) {
      map['progress_in_stage'] = Variable<double>(progressInStage);
    }
    map['confidence'] = Variable<String>(confidence);
    map['weakest_dimension'] = Variable<String>(weakestDimension);
    map['config_version'] = Variable<String>(configVersion);
    map['computed_at'] = Variable<DateTime>(computedAt);
    return map;
  }

  LevelSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return LevelSnapshotsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      overall: Value(overall),
      shown: Value(shown),
      stageCode: Value(stageCode),
      progressInStage: progressInStage == null && nullToAbsent
          ? const Value.absent()
          : Value(progressInStage),
      confidence: Value(confidence),
      weakestDimension: Value(weakestDimension),
      configVersion: Value(configVersion),
      computedAt: Value(computedAt),
    );
  }

  factory LevelSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelSnapshotRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      overall: serializer.fromJson<double>(json['overall']),
      shown: serializer.fromJson<double>(json['shown']),
      stageCode: serializer.fromJson<String>(json['stageCode']),
      progressInStage: serializer.fromJson<double?>(json['progressInStage']),
      confidence: serializer.fromJson<String>(json['confidence']),
      weakestDimension: serializer.fromJson<String>(json['weakestDimension']),
      configVersion: serializer.fromJson<String>(json['configVersion']),
      computedAt: serializer.fromJson<DateTime>(json['computedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'overall': serializer.toJson<double>(overall),
      'shown': serializer.toJson<double>(shown),
      'stageCode': serializer.toJson<String>(stageCode),
      'progressInStage': serializer.toJson<double?>(progressInStage),
      'confidence': serializer.toJson<String>(confidence),
      'weakestDimension': serializer.toJson<String>(weakestDimension),
      'configVersion': serializer.toJson<String>(configVersion),
      'computedAt': serializer.toJson<DateTime>(computedAt),
    };
  }

  LevelSnapshotRow copyWith({
    String? id,
    String? learnerId,
    double? overall,
    double? shown,
    String? stageCode,
    Value<double?> progressInStage = const Value.absent(),
    String? confidence,
    String? weakestDimension,
    String? configVersion,
    DateTime? computedAt,
  }) => LevelSnapshotRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    overall: overall ?? this.overall,
    shown: shown ?? this.shown,
    stageCode: stageCode ?? this.stageCode,
    progressInStage: progressInStage.present
        ? progressInStage.value
        : this.progressInStage,
    confidence: confidence ?? this.confidence,
    weakestDimension: weakestDimension ?? this.weakestDimension,
    configVersion: configVersion ?? this.configVersion,
    computedAt: computedAt ?? this.computedAt,
  );
  LevelSnapshotRow copyWithCompanion(LevelSnapshotsCompanion data) {
    return LevelSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      overall: data.overall.present ? data.overall.value : this.overall,
      shown: data.shown.present ? data.shown.value : this.shown,
      stageCode: data.stageCode.present ? data.stageCode.value : this.stageCode,
      progressInStage: data.progressInStage.present
          ? data.progressInStage.value
          : this.progressInStage,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      weakestDimension: data.weakestDimension.present
          ? data.weakestDimension.value
          : this.weakestDimension,
      configVersion: data.configVersion.present
          ? data.configVersion.value
          : this.configVersion,
      computedAt: data.computedAt.present
          ? data.computedAt.value
          : this.computedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelSnapshotRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('overall: $overall, ')
          ..write('shown: $shown, ')
          ..write('stageCode: $stageCode, ')
          ..write('progressInStage: $progressInStage, ')
          ..write('confidence: $confidence, ')
          ..write('weakestDimension: $weakestDimension, ')
          ..write('configVersion: $configVersion, ')
          ..write('computedAt: $computedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    learnerId,
    overall,
    shown,
    stageCode,
    progressInStage,
    confidence,
    weakestDimension,
    configVersion,
    computedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelSnapshotRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.overall == this.overall &&
          other.shown == this.shown &&
          other.stageCode == this.stageCode &&
          other.progressInStage == this.progressInStage &&
          other.confidence == this.confidence &&
          other.weakestDimension == this.weakestDimension &&
          other.configVersion == this.configVersion &&
          other.computedAt == this.computedAt);
}

class LevelSnapshotsCompanion extends UpdateCompanion<LevelSnapshotRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<double> overall;
  final Value<double> shown;
  final Value<String> stageCode;
  final Value<double?> progressInStage;
  final Value<String> confidence;
  final Value<String> weakestDimension;
  final Value<String> configVersion;
  final Value<DateTime> computedAt;
  final Value<int> rowid;
  const LevelSnapshotsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.overall = const Value.absent(),
    this.shown = const Value.absent(),
    this.stageCode = const Value.absent(),
    this.progressInStage = const Value.absent(),
    this.confidence = const Value.absent(),
    this.weakestDimension = const Value.absent(),
    this.configVersion = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelSnapshotsCompanion.insert({
    required String id,
    required String learnerId,
    required double overall,
    required double shown,
    required String stageCode,
    this.progressInStage = const Value.absent(),
    required String confidence,
    required String weakestDimension,
    required String configVersion,
    required DateTime computedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       overall = Value(overall),
       shown = Value(shown),
       stageCode = Value(stageCode),
       confidence = Value(confidence),
       weakestDimension = Value(weakestDimension),
       configVersion = Value(configVersion),
       computedAt = Value(computedAt);
  static Insertable<LevelSnapshotRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<double>? overall,
    Expression<double>? shown,
    Expression<String>? stageCode,
    Expression<double>? progressInStage,
    Expression<String>? confidence,
    Expression<String>? weakestDimension,
    Expression<String>? configVersion,
    Expression<DateTime>? computedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (overall != null) 'overall': overall,
      if (shown != null) 'shown': shown,
      if (stageCode != null) 'stage_code': stageCode,
      if (progressInStage != null) 'progress_in_stage': progressInStage,
      if (confidence != null) 'confidence': confidence,
      if (weakestDimension != null) 'weakest_dimension': weakestDimension,
      if (configVersion != null) 'config_version': configVersion,
      if (computedAt != null) 'computed_at': computedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelSnapshotsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<double>? overall,
    Value<double>? shown,
    Value<String>? stageCode,
    Value<double?>? progressInStage,
    Value<String>? confidence,
    Value<String>? weakestDimension,
    Value<String>? configVersion,
    Value<DateTime>? computedAt,
    Value<int>? rowid,
  }) {
    return LevelSnapshotsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      overall: overall ?? this.overall,
      shown: shown ?? this.shown,
      stageCode: stageCode ?? this.stageCode,
      progressInStage: progressInStage ?? this.progressInStage,
      confidence: confidence ?? this.confidence,
      weakestDimension: weakestDimension ?? this.weakestDimension,
      configVersion: configVersion ?? this.configVersion,
      computedAt: computedAt ?? this.computedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (overall.present) {
      map['overall'] = Variable<double>(overall.value);
    }
    if (shown.present) {
      map['shown'] = Variable<double>(shown.value);
    }
    if (stageCode.present) {
      map['stage_code'] = Variable<String>(stageCode.value);
    }
    if (progressInStage.present) {
      map['progress_in_stage'] = Variable<double>(progressInStage.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (weakestDimension.present) {
      map['weakest_dimension'] = Variable<String>(weakestDimension.value);
    }
    if (configVersion.present) {
      map['config_version'] = Variable<String>(configVersion.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<DateTime>(computedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('overall: $overall, ')
          ..write('shown: $shown, ')
          ..write('stageCode: $stageCode, ')
          ..write('progressInStage: $progressInStage, ')
          ..write('confidence: $confidence, ')
          ..write('weakestDimension: $weakestDimension, ')
          ..write('configVersion: $configVersion, ')
          ..write('computedAt: $computedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $LearnersTable learners = $LearnersTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $RecordingsTable recordings = $RecordingsTable(this);
  late final $RecordingDataTable recordingData = $RecordingDataTable(this);
  late final $SessionProgressTable sessionProgress = $SessionProgressTable(
    this,
  );
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $PendingEvaluationsTable pendingEvaluations =
      $PendingEvaluationsTable(this);
  late final $MetricSamplesTable metricSamples = $MetricSamplesTable(this);
  late final $DimensionScoresTable dimensionScores = $DimensionScoresTable(
    this,
  );
  late final $LevelSnapshotsTable levelSnapshots = $LevelSnapshotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    learners,
    events,
    recordings,
    recordingData,
    sessionProgress,
    cards,
    reviewLogs,
    pendingEvaluations,
    metricSamples,
    dimensionScores,
    levelSnapshots,
  ];
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$LearnersTableCreateCompanionBuilder = LearnersCompanion Function({
  required String id,
  required String name,
  Value<String> nativeLang,
  Value<String?> startLevel,
  Value<int?> dailyMinutes,
  Value<String?> sessionTime,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$LearnersTableUpdateCompanionBuilder = LearnersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> nativeLang,
  Value<String?> startLevel,
  Value<int?> dailyMinutes,
  Value<String?> sessionTime,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$LearnersTableReferences
    extends BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow> {
  $$LearnersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EventsTable, List<EventRow>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'learners__id__events__learner_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecordingsTable, List<RecordingRow>>
  _recordingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordings,
    aliasName: 'learners__id__recordings__learner_id',
  );

  $$RecordingsTableProcessedTableManager get recordingsRefs {
    final manager = $$RecordingsTableTableManager(
      $_db,
      $_db.recordings,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionProgressTable, List<SessionProgressRow>>
  _sessionProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionProgress,
    aliasName: 'learners__id__session_progress__learner_id',
  );

  $$SessionProgressTableProcessedTableManager get sessionProgressRefs {
    final manager = $$SessionProgressTableTableManager(
      $_db,
      $_db.sessionProgress,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardsTable, List<CardRow>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'learners__id__cards__learner_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DimensionScoresTable, List<DimensionScoreRow>>
  _dimensionScoresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dimensionScores,
    aliasName: 'learners__id__dimension_scores__learner_id',
  );

  $$DimensionScoresTableProcessedTableManager get dimensionScoresRefs {
    final manager = $$DimensionScoresTableTableManager(
      $_db,
      $_db.dimensionScores,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dimensionScoresRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LevelSnapshotsTable, List<LevelSnapshotRow>>
  _levelSnapshotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.levelSnapshots,
    aliasName: 'learners__id__level_snapshots__learner_id',
  );

  $$LevelSnapshotsTableProcessedTableManager get levelSnapshotsRefs {
    final manager = $$LevelSnapshotsTableTableManager(
      $_db,
      $_db.levelSnapshots,
    ).filter((f) => f.learnerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_levelSnapshotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LearnersTableFilterComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLevel => $composableBuilder(
    column: $table.startLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionTime => $composableBuilder(
    column: $table.sessionTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordingsRefs(
    Expression<bool> Function($$RecordingsTableFilterComposer f) f,
  ) {
    final $$RecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableFilterComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionProgressRefs(
    Expression<bool> Function($$SessionProgressTableFilterComposer f) f,
  ) {
    final $$SessionProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionProgress,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionProgressTableFilterComposer(
            $db: $db,
            $table: $db.sessionProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dimensionScoresRefs(
    Expression<bool> Function($$DimensionScoresTableFilterComposer f) f,
  ) {
    final $$DimensionScoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dimensionScores,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DimensionScoresTableFilterComposer(
            $db: $db,
            $table: $db.dimensionScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> levelSnapshotsRefs(
    Expression<bool> Function($$LevelSnapshotsTableFilterComposer f) f,
  ) {
    final $$LevelSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.levelSnapshots,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LevelSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.levelSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LearnersTableOrderingComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLevel => $composableBuilder(
    column: $table.startLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionTime => $composableBuilder(
    column: $table.sessionTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startLevel => $composableBuilder(
    column: $table.startLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionTime => $composableBuilder(
    column: $table.sessionTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordingsRefs<T extends Object>(
    Expression<T> Function($$RecordingsTableAnnotationComposer a) f,
  ) {
    final $$RecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionProgressRefs<T extends Object>(
    Expression<T> Function($$SessionProgressTableAnnotationComposer a) f,
  ) {
    final $$SessionProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionProgress,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dimensionScoresRefs<T extends Object>(
    Expression<T> Function($$DimensionScoresTableAnnotationComposer a) f,
  ) {
    final $$DimensionScoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dimensionScores,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DimensionScoresTableAnnotationComposer(
            $db: $db,
            $table: $db.dimensionScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> levelSnapshotsRefs<T extends Object>(
    Expression<T> Function($$LevelSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$LevelSnapshotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.levelSnapshots,
      getReferencedColumn: (t) => t.learnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LevelSnapshotsTableAnnotationComposer(
            $db: $db,
            $table: $db.levelSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LearnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearnersTable,
          LearnerRow,
          $$LearnersTableFilterComposer,
          $$LearnersTableOrderingComposer,
          $$LearnersTableAnnotationComposer,
          $$LearnersTableCreateCompanionBuilder,
          $$LearnersTableUpdateCompanionBuilder,
          (LearnerRow, $$LearnersTableReferences),
          LearnerRow,
          PrefetchHooks Function({
            bool eventsRefs,
            bool recordingsRefs,
            bool sessionProgressRefs,
            bool cardsRefs,
            bool dimensionScoresRefs,
            bool levelSnapshotsRefs,
          })
        > {
  $$LearnersTableTableManager(_$AppDatabase db, $LearnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nativeLang = const Value.absent(),
                Value<String?> startLevel = const Value.absent(),
                Value<int?> dailyMinutes = const Value.absent(),
                Value<String?> sessionTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion(
                id: id,
                name: name,
                nativeLang: nativeLang,
                startLevel: startLevel,
                dailyMinutes: dailyMinutes,
                sessionTime: sessionTime,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> nativeLang = const Value.absent(),
                Value<String?> startLevel = const Value.absent(),
                Value<int?> dailyMinutes = const Value.absent(),
                Value<String?> sessionTime = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion.insert(
                id: id,
                name: name,
                nativeLang: nativeLang,
                startLevel: startLevel,
                dailyMinutes: dailyMinutes,
                sessionTime: sessionTime,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnersTable, LearnerRow>(table),
                  $$LearnersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                eventsRefs = false,
                recordingsRefs = false,
                sessionProgressRefs = false,
                cardsRefs = false,
                dimensionScoresRefs = false,
                levelSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (eventsRefs) db.events,
                    if (recordingsRefs) db.recordings,
                    if (sessionProgressRefs) db.sessionProgress,
                    if (cardsRefs) db.cards,
                    if (dimensionScoresRefs) db.dimensionScores,
                    if (levelSnapshotsRefs) db.levelSnapshots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          EventRow,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                      if (recordingsRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          RecordingRow,
                          $RecordingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._recordingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).recordingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                      if (sessionProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          SessionProgressRow,
                          $SessionProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._sessionProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionProgressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                      if (cardsRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          CardRow,
                          $CardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._cardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).cardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                      if (dimensionScoresRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          DimensionScoreRow,
                          $DimensionScoresTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._dimensionScoresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).dimensionScoresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                      if (levelSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          LearnerRow,
                          $LearnersTable,
                          LevelSnapshotRow,
                          $LevelSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LearnersTableReferences
                              ._levelSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LearnersTableReferences(
                                db,
                                table,
                                p0,
                              ).levelSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'learner_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LearnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearnersTable,
      LearnerRow,
      $$LearnersTableFilterComposer,
      $$LearnersTableOrderingComposer,
      $$LearnersTableAnnotationComposer,
      $$LearnersTableCreateCompanionBuilder,
      $$LearnersTableUpdateCompanionBuilder,
      (LearnerRow, $$LearnersTableReferences),
      LearnerRow,
      PrefetchHooks Function({
        bool eventsRefs,
        bool recordingsRefs,
        bool sessionProgressRefs,
        bool cardsRefs,
        bool dimensionScoresRefs,
        bool levelSnapshotsRefs,
      })
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String learnerId,
  required String type,
  required String payload,
  required DateTime createdAt,
  required String deviceId,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> learnerId,
  Value<String> type,
  Value<String> payload,
  Value<DateTime> createdAt,
  Value<String> deviceId,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, EventRow> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('events__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, $$EventsTableReferences),
          EventRow,
          PrefetchHooks Function({bool learnerId})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                learnerId: learnerId,
                type: type,
                payload: payload,
                createdAt: createdAt,
                deviceId: deviceId,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String type,
                required String payload,
                required DateTime createdAt,
                required String deviceId,
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                learnerId: learnerId,
                type: type,
                payload: payload,
                createdAt: createdAt,
                deviceId: deviceId,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, EventRow>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({learnerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (learnerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.learnerId,
                        referencedTable: $$EventsTableReferences
                            ._learnerIdTable(db),
                        referencedColumn: $$EventsTableReferences
                            ._learnerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, $$EventsTableReferences),
      EventRow,
      PrefetchHooks Function({bool learnerId})
    >;
typedef $$RecordingsTableCreateCompanionBuilder = RecordingsCompanion Function({
  required String id,
  required String learnerId,
  required String contextType,
  required String contextId,
  required String filePath,
  required String codec,
  required double durationSec,
  required String deviceId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$RecordingsTableUpdateCompanionBuilder = RecordingsCompanion Function({
  Value<String> id,
  Value<String> learnerId,
  Value<String> contextType,
  Value<String> contextId,
  Value<String> filePath,
  Value<String> codec,
  Value<double> durationSec,
  Value<String> deviceId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$RecordingsTableReferences
    extends BaseReferences<_$AppDatabase, $RecordingsTable, RecordingRow> {
  $$RecordingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('recordings__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecordingDataTable, List<RecordingDataRow>>
  _recordingDataRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordingData,
    aliasName: 'recordings__id__recording_data__recording_id',
  );

  $$RecordingDataTableProcessedTableManager get recordingDataRefs {
    final manager = $$RecordingDataTableTableManager(
      $_db,
      $_db.recordingData,
    ).filter((f) => f.recordingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordingDataRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MetricSamplesTable, List<MetricSampleRow>>
  _metricSamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.metricSamples,
    aliasName: 'recordings__id__metric_samples__recording_id',
  );

  $$MetricSamplesTableProcessedTableManager get metricSamplesRefs {
    final manager = $$MetricSamplesTableTableManager(
      $_db,
      $_db.metricSamples,
    ).filter((f) => f.recordingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_metricSamplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecordingsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextType => $composableBuilder(
    column: $table.contextType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextId => $composableBuilder(
    column: $table.contextId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recordingDataRefs(
    Expression<bool> Function($$RecordingDataTableFilterComposer f) f,
  ) {
    final $$RecordingDataTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordingData,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingDataTableFilterComposer(
            $db: $db,
            $table: $db.recordingData,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> metricSamplesRefs(
    Expression<bool> Function($$MetricSamplesTableFilterComposer f) f,
  ) {
    final $$MetricSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metricSamples,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MetricSamplesTableFilterComposer(
            $db: $db,
            $table: $db.metricSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordingsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextType => $composableBuilder(
    column: $table.contextType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextId => $composableBuilder(
    column: $table.contextId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contextType => $composableBuilder(
    column: $table.contextType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contextId =>
      $composableBuilder(column: $table.contextId, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get codec =>
      $composableBuilder(column: $table.codec, builder: (column) => column);

  GeneratedColumn<double> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recordingDataRefs<T extends Object>(
    Expression<T> Function($$RecordingDataTableAnnotationComposer a) f,
  ) {
    final $$RecordingDataTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordingData,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingDataTableAnnotationComposer(
            $db: $db,
            $table: $db.recordingData,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> metricSamplesRefs<T extends Object>(
    Expression<T> Function($$MetricSamplesTableAnnotationComposer a) f,
  ) {
    final $$MetricSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metricSamples,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MetricSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.metricSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingsTable,
          RecordingRow,
          $$RecordingsTableFilterComposer,
          $$RecordingsTableOrderingComposer,
          $$RecordingsTableAnnotationComposer,
          $$RecordingsTableCreateCompanionBuilder,
          $$RecordingsTableUpdateCompanionBuilder,
          (RecordingRow, $$RecordingsTableReferences),
          RecordingRow,
          PrefetchHooks Function({
            bool learnerId,
            bool recordingDataRefs,
            bool metricSamplesRefs,
          })
        > {
  $$RecordingsTableTableManager(_$AppDatabase db, $RecordingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> contextType = const Value.absent(),
                Value<String> contextId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> codec = const Value.absent(),
                Value<double> durationSec = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingsCompanion(
                id: id,
                learnerId: learnerId,
                contextType: contextType,
                contextId: contextId,
                filePath: filePath,
                codec: codec,
                durationSec: durationSec,
                deviceId: deviceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String contextType,
                required String contextId,
                required String filePath,
                required String codec,
                required double durationSec,
                required String deviceId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RecordingsCompanion.insert(
                id: id,
                learnerId: learnerId,
                contextType: contextType,
                contextId: contextId,
                filePath: filePath,
                codec: codec,
                durationSec: durationSec,
                deviceId: deviceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordingsTable, RecordingRow>(table),
                  $$RecordingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                learnerId = false,
                recordingDataRefs = false,
                metricSamplesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recordingDataRefs) db.recordingData,
                    if (metricSamplesRefs) db.metricSamples,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (learnerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.learnerId,
                            referencedTable: $$RecordingsTableReferences
                                ._learnerIdTable(db),
                            referencedColumn: $$RecordingsTableReferences
                                ._learnerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recordingDataRefs)
                        await $_getPrefetchedDataByColumns<
                          RecordingRow,
                          $RecordingsTable,
                          RecordingDataRow,
                          $RecordingDataTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecordingsTableReferences
                              ._recordingDataRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecordingsTableReferences(
                                db,
                                table,
                                p0,
                              ).recordingDataRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recording_id',
                          typedResults: items,
                        ),
                      if (metricSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          RecordingRow,
                          $RecordingsTable,
                          MetricSampleRow,
                          $MetricSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecordingsTableReferences
                              ._metricSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecordingsTableReferences(
                                db,
                                table,
                                p0,
                              ).metricSamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recording_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingsTable,
      RecordingRow,
      $$RecordingsTableFilterComposer,
      $$RecordingsTableOrderingComposer,
      $$RecordingsTableAnnotationComposer,
      $$RecordingsTableCreateCompanionBuilder,
      $$RecordingsTableUpdateCompanionBuilder,
      (RecordingRow, $$RecordingsTableReferences),
      RecordingRow,
      PrefetchHooks Function({
        bool learnerId,
        bool recordingDataRefs,
        bool metricSamplesRefs,
      })
    >;
typedef $$RecordingDataTableCreateCompanionBuilder =
    RecordingDataCompanion Function({
      required String recordingId,
      Value<Uint8List?> wav,
      Value<String?> transcript,
      required String engine,
      Value<int> rowid,
    });
typedef $$RecordingDataTableUpdateCompanionBuilder =
    RecordingDataCompanion Function({
      Value<String> recordingId,
      Value<Uint8List?> wav,
      Value<String?> transcript,
      Value<String> engine,
      Value<int> rowid,
    });

final class $$RecordingDataTableReferences
    extends
        BaseReferences<_$AppDatabase, $RecordingDataTable, RecordingDataRow> {
  $$RecordingDataTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecordingsTable _recordingIdTable(_$AppDatabase db) =>
      db.recordings.createAlias('recording_data__recording_id__recordings__id');

  $$RecordingsTableProcessedTableManager get recordingId {
    final $_column = $_itemColumn<String>('recording_id')!;

    final manager = $$RecordingsTableTableManager(
      $_db,
      $_db.recordings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecordingDataTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingDataTable> {
  $$RecordingDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get wav => $composableBuilder(
    column: $table.wav,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordingsTableFilterComposer get recordingId {
    final $$RecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableFilterComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordingDataTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingDataTable> {
  $$RecordingDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get wav => $composableBuilder(
    column: $table.wav,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordingsTableOrderingComposer get recordingId {
    final $$RecordingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableOrderingComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordingDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingDataTable> {
  $$RecordingDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get wav =>
      $composableBuilder(column: $table.wav, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  $$RecordingsTableAnnotationComposer get recordingId {
    final $$RecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordingDataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingDataTable,
          RecordingDataRow,
          $$RecordingDataTableFilterComposer,
          $$RecordingDataTableOrderingComposer,
          $$RecordingDataTableAnnotationComposer,
          $$RecordingDataTableCreateCompanionBuilder,
          $$RecordingDataTableUpdateCompanionBuilder,
          (RecordingDataRow, $$RecordingDataTableReferences),
          RecordingDataRow,
          PrefetchHooks Function({bool recordingId})
        > {
  $$RecordingDataTableTableManager(_$AppDatabase db, $RecordingDataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> recordingId = const Value.absent(),
                Value<Uint8List?> wav = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingDataCompanion(
                recordingId: recordingId,
                wav: wav,
                transcript: transcript,
                engine: engine,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recordingId,
                Value<Uint8List?> wav = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                required String engine,
                Value<int> rowid = const Value.absent(),
              }) => RecordingDataCompanion.insert(
                recordingId: recordingId,
                wav: wav,
                transcript: transcript,
                engine: engine,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordingDataTable, RecordingDataRow>(table),
                  $$RecordingDataTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recordingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recordingId,
                        referencedTable: $$RecordingDataTableReferences
                            ._recordingIdTable(db),
                        referencedColumn: $$RecordingDataTableReferences
                            ._recordingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecordingDataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingDataTable,
      RecordingDataRow,
      $$RecordingDataTableFilterComposer,
      $$RecordingDataTableOrderingComposer,
      $$RecordingDataTableAnnotationComposer,
      $$RecordingDataTableCreateCompanionBuilder,
      $$RecordingDataTableUpdateCompanionBuilder,
      (RecordingDataRow, $$RecordingDataTableReferences),
      RecordingDataRow,
      PrefetchHooks Function({bool recordingId})
    >;
typedef $$SessionProgressTableCreateCompanionBuilder =
    SessionProgressCompanion Function({
      required String sessionId,
      required String learnerId,
      required String unitId,
      required String lessonId,
      required String mode,
      required int stepIndex,
      required int stepElapsedSec,
      required int totalElapsedSec,
      required String status,
      required DateTime startedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SessionProgressTableUpdateCompanionBuilder =
    SessionProgressCompanion Function({
      Value<String> sessionId,
      Value<String> learnerId,
      Value<String> unitId,
      Value<String> lessonId,
      Value<String> mode,
      Value<int> stepIndex,
      Value<int> stepElapsedSec,
      Value<int> totalElapsedSec,
      Value<String> status,
      Value<DateTime> startedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SessionProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SessionProgressTable,
          SessionProgressRow
        > {
  $$SessionProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('session_progress__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionProgressTableFilterComposer
    extends Composer<_$AppDatabase, $SessionProgressTable> {
  $$SessionProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepElapsedSec => $composableBuilder(
    column: $table.stepElapsedSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalElapsedSec => $composableBuilder(
    column: $table.totalElapsedSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionProgressTable> {
  $$SessionProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepElapsedSec => $composableBuilder(
    column: $table.stepElapsedSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalElapsedSec => $composableBuilder(
    column: $table.totalElapsedSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionProgressTable> {
  $$SessionProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<int> get stepElapsedSec => $composableBuilder(
    column: $table.stepElapsedSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalElapsedSec => $composableBuilder(
    column: $table.totalElapsedSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionProgressTable,
          SessionProgressRow,
          $$SessionProgressTableFilterComposer,
          $$SessionProgressTableOrderingComposer,
          $$SessionProgressTableAnnotationComposer,
          $$SessionProgressTableCreateCompanionBuilder,
          $$SessionProgressTableUpdateCompanionBuilder,
          (SessionProgressRow, $$SessionProgressTableReferences),
          SessionProgressRow,
          PrefetchHooks Function({bool learnerId})
        > {
  $$SessionProgressTableTableManager(
    _$AppDatabase db,
    $SessionProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<int> stepElapsedSec = const Value.absent(),
                Value<int> totalElapsedSec = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionProgressCompanion(
                sessionId: sessionId,
                learnerId: learnerId,
                unitId: unitId,
                lessonId: lessonId,
                mode: mode,
                stepIndex: stepIndex,
                stepElapsedSec: stepElapsedSec,
                totalElapsedSec: totalElapsedSec,
                status: status,
                startedAt: startedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String learnerId,
                required String unitId,
                required String lessonId,
                required String mode,
                required int stepIndex,
                required int stepElapsedSec,
                required int totalElapsedSec,
                required String status,
                required DateTime startedAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionProgressCompanion.insert(
                sessionId: sessionId,
                learnerId: learnerId,
                unitId: unitId,
                lessonId: lessonId,
                mode: mode,
                stepIndex: stepIndex,
                stepElapsedSec: stepElapsedSec,
                totalElapsedSec: totalElapsedSec,
                status: status,
                startedAt: startedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionProgressTable, SessionProgressRow>(table),
                  $$SessionProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({learnerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (learnerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.learnerId,
                        referencedTable: $$SessionProgressTableReferences
                            ._learnerIdTable(db),
                        referencedColumn: $$SessionProgressTableReferences
                            ._learnerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionProgressTable,
      SessionProgressRow,
      $$SessionProgressTableFilterComposer,
      $$SessionProgressTableOrderingComposer,
      $$SessionProgressTableAnnotationComposer,
      $$SessionProgressTableCreateCompanionBuilder,
      $$SessionProgressTableUpdateCompanionBuilder,
      (SessionProgressRow, $$SessionProgressTableReferences),
      SessionProgressRow,
      PrefetchHooks Function({bool learnerId})
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  required String id,
  required String learnerId,
  required String type,
  required String sourceType,
  required String sourceId,
  required String unitId,
  required String data,
  required DateTime due,
  required bool isNew,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<String> id,
  Value<String> learnerId,
  Value<String> type,
  Value<String> sourceType,
  Value<String> sourceId,
  Value<String> unitId,
  Value<String> data,
  Value<DateTime> due,
  Value<bool> isNew,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CardRow> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('cards__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewLogsTable, List<ReviewLogRow>>
  _reviewLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewLogs,
    aliasName: 'cards__id__review_logs__card_id',
  );

  $$ReviewLogsTableProcessedTableManager get reviewLogsRefs {
    final manager = $$ReviewLogsTableTableManager(
      $_db,
      $_db.reviewLogs,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewLogsRefs(
    Expression<bool> Function($$ReviewLogsTableFilterComposer f) f,
  ) {
    final $$ReviewLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableFilterComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewLogsRefs<T extends Object>(
    Expression<T> Function($$ReviewLogsTableAnnotationComposer a) f,
  ) {
    final $$ReviewLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, $$CardsTableReferences),
          CardRow,
          PrefetchHooks Function({bool learnerId, bool reviewLogsRefs})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<DateTime> due = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                learnerId: learnerId,
                type: type,
                sourceType: sourceType,
                sourceId: sourceId,
                unitId: unitId,
                data: data,
                due: due,
                isNew: isNew,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String type,
                required String sourceType,
                required String sourceId,
                required String unitId,
                required String data,
                required DateTime due,
                required bool isNew,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                learnerId: learnerId,
                type: type,
                sourceType: sourceType,
                sourceId: sourceId,
                unitId: unitId,
                data: data,
                due: due,
                isNew: isNew,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({learnerId = false, reviewLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reviewLogsRefs) db.reviewLogs],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (learnerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.learnerId,
                        referencedTable: $$CardsTableReferences._learnerIdTable(
                          db,
                        ),
                        referencedColumn: $$CardsTableReferences
                            ._learnerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      CardRow,
                      $CardsTable,
                      ReviewLogRow,
                      $ReviewLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences
                          ._reviewLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).reviewLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'card_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, $$CardsTableReferences),
      CardRow,
      PrefetchHooks Function({bool learnerId, bool reviewLogsRefs})
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  required String id,
  required String cardId,
  required int rating,
  required DateTime reviewedAt,
  Value<int?> durationMs,
  required bool wasNew,
  Value<int> rowid,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<String> id,
  Value<String> cardId,
  Value<int> rating,
  Value<DateTime> reviewedAt,
  Value<int?> durationMs,
  Value<bool> wasNew,
  Value<int> rowid,
});

final class $$ReviewLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow> {
  $$ReviewLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('review_logs__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<String>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasNew => $composableBuilder(
    column: $table.wasNew,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasNew => $composableBuilder(
    column: $table.wasNew,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasNew =>
      $composableBuilder(column: $table.wasNew, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (ReviewLogRow, $$ReviewLogsTableReferences),
          ReviewLogRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<bool> wasNew = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                cardId: cardId,
                rating: rating,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                wasNew: wasNew,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cardId,
                required int rating,
                required DateTime reviewedAt,
                Value<int?> durationMs = const Value.absent(),
                required bool wasNew,
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                cardId: cardId,
                rating: rating,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                wasNew: wasNew,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  $$ReviewLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewLogsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$ReviewLogsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLogRow, $$ReviewLogsTableReferences),
      ReviewLogRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$PendingEvaluationsTableCreateCompanionBuilder =
    PendingEvaluationsCompanion Function({
      required String id,
      required String role,
      required String sourceId,
      required String promptText,
      Value<String> status,
      Value<String> mode,
      Value<String?> resultJson,
      required DateTime createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$PendingEvaluationsTableUpdateCompanionBuilder =
    PendingEvaluationsCompanion Function({
      Value<String> id,
      Value<String> role,
      Value<String> sourceId,
      Value<String> promptText,
      Value<String> status,
      Value<String> mode,
      Value<String?> resultJson,
      Value<DateTime> createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$PendingEvaluationsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingEvaluationsTable> {
  $$PendingEvaluationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptText => $composableBuilder(
    column: $table.promptText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingEvaluationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingEvaluationsTable> {
  $$PendingEvaluationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptText => $composableBuilder(
    column: $table.promptText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingEvaluationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingEvaluationsTable> {
  $$PendingEvaluationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get promptText => $composableBuilder(
    column: $table.promptText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$PendingEvaluationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingEvaluationsTable,
          PendingEvaluationRow,
          $$PendingEvaluationsTableFilterComposer,
          $$PendingEvaluationsTableOrderingComposer,
          $$PendingEvaluationsTableAnnotationComposer,
          $$PendingEvaluationsTableCreateCompanionBuilder,
          $$PendingEvaluationsTableUpdateCompanionBuilder,
          (
            PendingEvaluationRow,
            BaseReferences<
              _$AppDatabase,
              $PendingEvaluationsTable,
              PendingEvaluationRow
            >,
          ),
          PendingEvaluationRow,
          PrefetchHooks Function()
        > {
  $$PendingEvaluationsTableTableManager(
    _$AppDatabase db,
    $PendingEvaluationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingEvaluationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingEvaluationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingEvaluationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> promptText = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> resultJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingEvaluationsCompanion(
                id: id,
                role: role,
                sourceId: sourceId,
                promptText: promptText,
                status: status,
                mode: mode,
                resultJson: resultJson,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String role,
                required String sourceId,
                required String promptText,
                Value<String> status = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> resultJson = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingEvaluationsCompanion.insert(
                id: id,
                role: role,
                sourceId: sourceId,
                promptText: promptText,
                status: status,
                mode: mode,
                resultJson: resultJson,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingEvaluationsTable, PendingEvaluationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingEvaluationsTable,
                    PendingEvaluationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingEvaluationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingEvaluationsTable,
      PendingEvaluationRow,
      $$PendingEvaluationsTableFilterComposer,
      $$PendingEvaluationsTableOrderingComposer,
      $$PendingEvaluationsTableAnnotationComposer,
      $$PendingEvaluationsTableCreateCompanionBuilder,
      $$PendingEvaluationsTableUpdateCompanionBuilder,
      (
        PendingEvaluationRow,
        BaseReferences<
          _$AppDatabase,
          $PendingEvaluationsTable,
          PendingEvaluationRow
        >,
      ),
      PendingEvaluationRow,
      PrefetchHooks Function()
    >;
typedef $$MetricSamplesTableCreateCompanionBuilder =
    MetricSamplesCompanion Function({
      required String id,
      required String recordingId,
      required String metricKey,
      required double rawValue,
      required double levelValue,
      required String configVersion,
      Value<int> rowid,
    });
typedef $$MetricSamplesTableUpdateCompanionBuilder =
    MetricSamplesCompanion Function({
      Value<String> id,
      Value<String> recordingId,
      Value<String> metricKey,
      Value<double> rawValue,
      Value<double> levelValue,
      Value<String> configVersion,
      Value<int> rowid,
    });

final class $$MetricSamplesTableReferences
    extends
        BaseReferences<_$AppDatabase, $MetricSamplesTable, MetricSampleRow> {
  $$MetricSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecordingsTable _recordingIdTable(_$AppDatabase db) =>
      db.recordings.createAlias('metric_samples__recording_id__recordings__id');

  $$RecordingsTableProcessedTableManager get recordingId {
    final $_column = $_itemColumn<String>('recording_id')!;

    final manager = $$RecordingsTableTableManager(
      $_db,
      $_db.recordings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MetricSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $MetricSamplesTable> {
  $$MetricSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get levelValue => $composableBuilder(
    column: $table.levelValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordingsTableFilterComposer get recordingId {
    final $$RecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableFilterComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetricSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $MetricSamplesTable> {
  $$MetricSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get levelValue => $composableBuilder(
    column: $table.levelValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordingsTableOrderingComposer get recordingId {
    final $$RecordingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableOrderingComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetricSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetricSamplesTable> {
  $$MetricSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get metricKey =>
      $composableBuilder(column: $table.metricKey, builder: (column) => column);

  GeneratedColumn<double> get rawValue =>
      $composableBuilder(column: $table.rawValue, builder: (column) => column);

  GeneratedColumn<double> get levelValue => $composableBuilder(
    column: $table.levelValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => column,
  );

  $$RecordingsTableAnnotationComposer get recordingId {
    final $$RecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetricSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetricSamplesTable,
          MetricSampleRow,
          $$MetricSamplesTableFilterComposer,
          $$MetricSamplesTableOrderingComposer,
          $$MetricSamplesTableAnnotationComposer,
          $$MetricSamplesTableCreateCompanionBuilder,
          $$MetricSamplesTableUpdateCompanionBuilder,
          (MetricSampleRow, $$MetricSamplesTableReferences),
          MetricSampleRow,
          PrefetchHooks Function({bool recordingId})
        > {
  $$MetricSamplesTableTableManager(_$AppDatabase db, $MetricSamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetricSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetricSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetricSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recordingId = const Value.absent(),
                Value<String> metricKey = const Value.absent(),
                Value<double> rawValue = const Value.absent(),
                Value<double> levelValue = const Value.absent(),
                Value<String> configVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetricSamplesCompanion(
                id: id,
                recordingId: recordingId,
                metricKey: metricKey,
                rawValue: rawValue,
                levelValue: levelValue,
                configVersion: configVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recordingId,
                required String metricKey,
                required double rawValue,
                required double levelValue,
                required String configVersion,
                Value<int> rowid = const Value.absent(),
              }) => MetricSamplesCompanion.insert(
                id: id,
                recordingId: recordingId,
                metricKey: metricKey,
                rawValue: rawValue,
                levelValue: levelValue,
                configVersion: configVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetricSamplesTable, MetricSampleRow>(table),
                  $$MetricSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recordingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recordingId,
                        referencedTable: $$MetricSamplesTableReferences
                            ._recordingIdTable(db),
                        referencedColumn: $$MetricSamplesTableReferences
                            ._recordingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MetricSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetricSamplesTable,
      MetricSampleRow,
      $$MetricSamplesTableFilterComposer,
      $$MetricSamplesTableOrderingComposer,
      $$MetricSamplesTableAnnotationComposer,
      $$MetricSamplesTableCreateCompanionBuilder,
      $$MetricSamplesTableUpdateCompanionBuilder,
      (MetricSampleRow, $$MetricSamplesTableReferences),
      MetricSampleRow,
      PrefetchHooks Function({bool recordingId})
    >;
typedef $$DimensionScoresTableCreateCompanionBuilder =
    DimensionScoresCompanion Function({
      required String id,
      required String learnerId,
      required String dimension,
      Value<double?> sessionScore,
      Value<double?> aiScore,
      Value<double?> smoothed,
      required int sampleCount,
      Value<bool> needsReview,
      required String configVersion,
      required DateTime computedAt,
      Value<int> rowid,
    });
typedef $$DimensionScoresTableUpdateCompanionBuilder =
    DimensionScoresCompanion Function({
      Value<String> id,
      Value<String> learnerId,
      Value<String> dimension,
      Value<double?> sessionScore,
      Value<double?> aiScore,
      Value<double?> smoothed,
      Value<int> sampleCount,
      Value<bool> needsReview,
      Value<String> configVersion,
      Value<DateTime> computedAt,
      Value<int> rowid,
    });

final class $$DimensionScoresTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DimensionScoresTable,
          DimensionScoreRow
        > {
  $$DimensionScoresTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('dimension_scores__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DimensionScoresTableFilterComposer
    extends Composer<_$AppDatabase, $DimensionScoresTable> {
  $$DimensionScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sessionScore => $composableBuilder(
    column: $table.sessionScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aiScore => $composableBuilder(
    column: $table.aiScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get smoothed => $composableBuilder(
    column: $table.smoothed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DimensionScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $DimensionScoresTable> {
  $$DimensionScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sessionScore => $composableBuilder(
    column: $table.sessionScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aiScore => $composableBuilder(
    column: $table.aiScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get smoothed => $composableBuilder(
    column: $table.smoothed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DimensionScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $DimensionScoresTable> {
  $$DimensionScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dimension =>
      $composableBuilder(column: $table.dimension, builder: (column) => column);

  GeneratedColumn<double> get sessionScore => $composableBuilder(
    column: $table.sessionScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get aiScore =>
      $composableBuilder(column: $table.aiScore, builder: (column) => column);

  GeneratedColumn<double> get smoothed =>
      $composableBuilder(column: $table.smoothed, builder: (column) => column);

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => column,
  );

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DimensionScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DimensionScoresTable,
          DimensionScoreRow,
          $$DimensionScoresTableFilterComposer,
          $$DimensionScoresTableOrderingComposer,
          $$DimensionScoresTableAnnotationComposer,
          $$DimensionScoresTableCreateCompanionBuilder,
          $$DimensionScoresTableUpdateCompanionBuilder,
          (DimensionScoreRow, $$DimensionScoresTableReferences),
          DimensionScoreRow,
          PrefetchHooks Function({bool learnerId})
        > {
  $$DimensionScoresTableTableManager(
    _$AppDatabase db,
    $DimensionScoresTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DimensionScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DimensionScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DimensionScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> dimension = const Value.absent(),
                Value<double?> sessionScore = const Value.absent(),
                Value<double?> aiScore = const Value.absent(),
                Value<double?> smoothed = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<String> configVersion = const Value.absent(),
                Value<DateTime> computedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DimensionScoresCompanion(
                id: id,
                learnerId: learnerId,
                dimension: dimension,
                sessionScore: sessionScore,
                aiScore: aiScore,
                smoothed: smoothed,
                sampleCount: sampleCount,
                needsReview: needsReview,
                configVersion: configVersion,
                computedAt: computedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String dimension,
                Value<double?> sessionScore = const Value.absent(),
                Value<double?> aiScore = const Value.absent(),
                Value<double?> smoothed = const Value.absent(),
                required int sampleCount,
                Value<bool> needsReview = const Value.absent(),
                required String configVersion,
                required DateTime computedAt,
                Value<int> rowid = const Value.absent(),
              }) => DimensionScoresCompanion.insert(
                id: id,
                learnerId: learnerId,
                dimension: dimension,
                sessionScore: sessionScore,
                aiScore: aiScore,
                smoothed: smoothed,
                sampleCount: sampleCount,
                needsReview: needsReview,
                configVersion: configVersion,
                computedAt: computedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DimensionScoresTable, DimensionScoreRow>(table),
                  $$DimensionScoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({learnerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (learnerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.learnerId,
                        referencedTable: $$DimensionScoresTableReferences
                            ._learnerIdTable(db),
                        referencedColumn: $$DimensionScoresTableReferences
                            ._learnerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DimensionScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DimensionScoresTable,
      DimensionScoreRow,
      $$DimensionScoresTableFilterComposer,
      $$DimensionScoresTableOrderingComposer,
      $$DimensionScoresTableAnnotationComposer,
      $$DimensionScoresTableCreateCompanionBuilder,
      $$DimensionScoresTableUpdateCompanionBuilder,
      (DimensionScoreRow, $$DimensionScoresTableReferences),
      DimensionScoreRow,
      PrefetchHooks Function({bool learnerId})
    >;
typedef $$LevelSnapshotsTableCreateCompanionBuilder =
    LevelSnapshotsCompanion Function({
      required String id,
      required String learnerId,
      required double overall,
      required double shown,
      required String stageCode,
      Value<double?> progressInStage,
      required String confidence,
      required String weakestDimension,
      required String configVersion,
      required DateTime computedAt,
      Value<int> rowid,
    });
typedef $$LevelSnapshotsTableUpdateCompanionBuilder =
    LevelSnapshotsCompanion Function({
      Value<String> id,
      Value<String> learnerId,
      Value<double> overall,
      Value<double> shown,
      Value<String> stageCode,
      Value<double?> progressInStage,
      Value<String> confidence,
      Value<String> weakestDimension,
      Value<String> configVersion,
      Value<DateTime> computedAt,
      Value<int> rowid,
    });

final class $$LevelSnapshotsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LevelSnapshotsTable, LevelSnapshotRow> {
  $$LevelSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LearnersTable _learnerIdTable(_$AppDatabase db) =>
      db.learners.createAlias('level_snapshots__learner_id__learners__id');

  $$LearnersTableProcessedTableManager get learnerId {
    final $_column = $_itemColumn<String>('learner_id')!;

    final manager = $$LearnersTableTableManager(
      $_db,
      $_db.learners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LevelSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $LevelSnapshotsTable> {
  $$LevelSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get overall => $composableBuilder(
    column: $table.overall,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stageCode => $composableBuilder(
    column: $table.stageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progressInStage => $composableBuilder(
    column: $table.progressInStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weakestDimension => $composableBuilder(
    column: $table.weakestDimension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LearnersTableFilterComposer get learnerId {
    final $$LearnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableFilterComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelSnapshotsTable> {
  $$LevelSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get overall => $composableBuilder(
    column: $table.overall,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stageCode => $composableBuilder(
    column: $table.stageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressInStage => $composableBuilder(
    column: $table.progressInStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weakestDimension => $composableBuilder(
    column: $table.weakestDimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LearnersTableOrderingComposer get learnerId {
    final $$LearnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableOrderingComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelSnapshotsTable> {
  $$LevelSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get overall =>
      $composableBuilder(column: $table.overall, builder: (column) => column);

  GeneratedColumn<double> get shown =>
      $composableBuilder(column: $table.shown, builder: (column) => column);

  GeneratedColumn<String> get stageCode =>
      $composableBuilder(column: $table.stageCode, builder: (column) => column);

  GeneratedColumn<double> get progressInStage => $composableBuilder(
    column: $table.progressInStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weakestDimension => $composableBuilder(
    column: $table.weakestDimension,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => column,
  );

  $$LearnersTableAnnotationComposer get learnerId {
    final $$LearnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnerId,
      referencedTable: $db.learners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearnersTableAnnotationComposer(
            $db: $db,
            $table: $db.learners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelSnapshotsTable,
          LevelSnapshotRow,
          $$LevelSnapshotsTableFilterComposer,
          $$LevelSnapshotsTableOrderingComposer,
          $$LevelSnapshotsTableAnnotationComposer,
          $$LevelSnapshotsTableCreateCompanionBuilder,
          $$LevelSnapshotsTableUpdateCompanionBuilder,
          (LevelSnapshotRow, $$LevelSnapshotsTableReferences),
          LevelSnapshotRow,
          PrefetchHooks Function({bool learnerId})
        > {
  $$LevelSnapshotsTableTableManager(
    _$AppDatabase db,
    $LevelSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<double> overall = const Value.absent(),
                Value<double> shown = const Value.absent(),
                Value<String> stageCode = const Value.absent(),
                Value<double?> progressInStage = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<String> weakestDimension = const Value.absent(),
                Value<String> configVersion = const Value.absent(),
                Value<DateTime> computedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelSnapshotsCompanion(
                id: id,
                learnerId: learnerId,
                overall: overall,
                shown: shown,
                stageCode: stageCode,
                progressInStage: progressInStage,
                confidence: confidence,
                weakestDimension: weakestDimension,
                configVersion: configVersion,
                computedAt: computedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required double overall,
                required double shown,
                required String stageCode,
                Value<double?> progressInStage = const Value.absent(),
                required String confidence,
                required String weakestDimension,
                required String configVersion,
                required DateTime computedAt,
                Value<int> rowid = const Value.absent(),
              }) => LevelSnapshotsCompanion.insert(
                id: id,
                learnerId: learnerId,
                overall: overall,
                shown: shown,
                stageCode: stageCode,
                progressInStage: progressInStage,
                confidence: confidence,
                weakestDimension: weakestDimension,
                configVersion: configVersion,
                computedAt: computedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelSnapshotsTable, LevelSnapshotRow>(table),
                  $$LevelSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({learnerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (learnerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.learnerId,
                        referencedTable: $$LevelSnapshotsTableReferences
                            ._learnerIdTable(db),
                        referencedColumn: $$LevelSnapshotsTableReferences
                            ._learnerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LevelSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelSnapshotsTable,
      LevelSnapshotRow,
      $$LevelSnapshotsTableFilterComposer,
      $$LevelSnapshotsTableOrderingComposer,
      $$LevelSnapshotsTableAnnotationComposer,
      $$LevelSnapshotsTableCreateCompanionBuilder,
      $$LevelSnapshotsTableUpdateCompanionBuilder,
      (LevelSnapshotRow, $$LevelSnapshotsTableReferences),
      LevelSnapshotRow,
      PrefetchHooks Function({bool learnerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$LearnersTableTableManager get learners =>
      $$LearnersTableTableManager(_db, _db.learners);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$RecordingsTableTableManager get recordings =>
      $$RecordingsTableTableManager(_db, _db.recordings);
  $$RecordingDataTableTableManager get recordingData =>
      $$RecordingDataTableTableManager(_db, _db.recordingData);
  $$SessionProgressTableTableManager get sessionProgress =>
      $$SessionProgressTableTableManager(_db, _db.sessionProgress);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$PendingEvaluationsTableTableManager get pendingEvaluations =>
      $$PendingEvaluationsTableTableManager(_db, _db.pendingEvaluations);
  $$MetricSamplesTableTableManager get metricSamples =>
      $$MetricSamplesTableTableManager(_db, _db.metricSamples);
  $$DimensionScoresTableTableManager get dimensionScores =>
      $$DimensionScoresTableTableManager(_db, _db.dimensionScores);
  $$LevelSnapshotsTableTableManager get levelSnapshots =>
      $$LevelSnapshotsTableTableManager(_db, _db.levelSnapshots);
}
