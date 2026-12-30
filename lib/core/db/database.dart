import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

part 'database.g.dart';

// ─── الإعدادات المحلية ────────────────────────────────────────────────────

/// قيم بسيطة تخص هذا الجهاز (مثل معرّف الجهاز).
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

// ─── نشاط المتعلم: سجل الأحداث مصدر الحقيقة ──────────────────────────────

@DataClassName('LearnerRow')
class Learners extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nativeLang => text().withDefault(const Constant('ar'))();
  TextColumn get startLevel => text().nullable()();
  IntColumn get dailyMinutes => integer().nullable()();

  /// موعد الجلسة الثابت بصيغة HH:mm.
  TextColumn get sessionTime => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// رمز الحساب في شاشة «من يتعلّم الآن؟» (إيموجي).
  TextColumn get avatar => text().nullable()();

  /// حساب أحد الوالدين: يتعلّم مثل غيره، ويفتح لوحة المتابعة برمز.
  BoolColumn get isParent => boolean().withDefault(const Constant(false))();

  /// الجهاز الذي أُنشئ عليه الحساب. حساب من جهاز آخر (وصل بالمزامنة) يظهر في لوحة الوالدين فقط.
  /// فارغ في الحسابات القديمة: تُعد من هذا الجهاز.
  TextColumn get homeDeviceId => text().nullable()();

  /// حساب مخفي: سجله يبقى (السجل لا يُحذف) ولا يظهر في الاختيار.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// حدث مختوم بالوقت لا يُعدَّل ولا يُحذف (يفرض ذلك مُشغِّلان في القاعدة).
/// المعرّف UUID يجعل دمج بيانات الهاتف والحاسوب آمناً دون تكرار.
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text().references(Learners, #id)();
  TextColumn get type => text()();

  /// JSON.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get deviceId => text()();

  /// الحقل الوحيد المسموح بتحديثه، للمزامنة لاحقاً.
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecordingRow')
class Recordings extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text().references(Learners, #id)();

  /// shadowing, task, conversation, checkpoint
  TextColumn get contextType => text()();
  TextColumn get contextId => text()();

  /// مسار نسبي داخل مجلد بيانات التطبيق، حتى ينتقل مع النسخة الاحتياطية.
  TextColumn get filePath => text()();
  TextColumn get codec => text()();
  RealColumn get durationSec => real()();
  TextColumn get deviceId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// بيانات التسجيل نفسها داخل قاعدة البيانات (لا ملفات متفرقة): تعمل على الويب
/// كما على الجوال، وتنتقل مع النسخة الاحتياطية في ملف واحد.
/// filePath في Recordings يساوي 'db' حين يكون الصوت هنا.
@DataClassName('RecordingDataRow')
class RecordingData extends Table {
  TextColumn get recordingId => text().references(Recordings, #id)();

  /// WAV أحادي 16 كيلوهرتز؛ فارغ إن رفض المتصفح الميكروفون واكتفينا بالتعرّف.
  BlobColumn get wav => blob().nullable()();

  /// ما سمعه محرك التعرّف، كما هو.
  TextColumn get transcript => text().nullable()();

  /// web_speech أو whisper أو none.
  TextColumn get engine => text()();

  @override
  Set<Column> get primaryKey => {recordingId};
}

/// طابور الذكاء الاصطناعي في الوضعين: اليدوي (نسخ ولصق) والواجهة البرمجية.
/// موضع الجلسة الجارية، يُحدَّث كل بضع ثوانٍ حتى تُستأنف بعد انقطاع الكهرباء
/// أو إغلاق التطبيق. حالة مشتقة: الأحداث هي السجل الدائم لما حدث.
@DataClassName('SessionProgressRow')
class SessionProgress extends Table {
  TextColumn get sessionId => text()();
  TextColumn get learnerId => text().references(Learners, #id)();
  TextColumn get unitId => text()();
  TextColumn get lessonId => text()();

  /// full, minimum, review
  TextColumn get mode => text()();
  IntColumn get stepIndex => integer()();
  IntColumn get stepElapsedSec => integer()();
  IntColumn get totalElapsedSec => integer()();

  /// active, review, completed
  TextColumn get status => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {sessionId};
}

/// بطاقة مراجعة. نصوصها وحالة FSRS في [data] (JSON)، والموعد مستخرج منها
/// في عمود مستقل لاستعلام المستحق بسرعة.
@DataClassName('CardRow')
class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text().references(Learners, #id)();

  /// recognize, produce, cloze, fix
  TextColumn get type => text()();

  /// chunk, personal, error
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  TextColumn get unitId => text()();
  TextColumn get data => text()();
  DateTimeColumn get due => dateTime()();
  BoolColumn get isNew => boolean()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReviewLogRow')
class ReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get cardId => text().references(Cards, #id)();

  /// 1 نسيت، 2 صعب، 3 جيد، 4 سهل
  IntColumn get rating => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get durationMs => integer().nullable()();
  BoolColumn get wasNew => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PendingEvaluationRow')
class PendingEvaluations extends Table {
  TextColumn get id => text()();

  /// evaluator, partner, drafter
  TextColumn get role => text()();
  TextColumn get sourceId => text()();
  TextColumn get promptText => text()();

  /// pending, copied, done, failed
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// manual, api
  TextColumn get mode => text().withDefault(const Constant('manual'))();
  TextColumn get resultJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── الحالة المشتقة: تُحسب من السجل ويمكن إعادة بنائها ───────────────────

@DataClassName('MetricSampleRow')
class MetricSamples extends Table {
  TextColumn get id => text()();
  TextColumn get recordingId => text().references(Recordings, #id)();
  TextColumn get metricKey => text()();
  RealColumn get rawValue => real()();

  /// رقم المستوى m (الخطوة 1).
  RealColumn get levelValue => real()();

  /// إصدار assessment.config.json الذي حُسب به.
  TextColumn get configVersion => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DimensionScoreRow')
class DimensionScores extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text().references(Learners, #id)();
  TextColumn get dimension => text()();

  /// D (الخطوة 2)؛ فارغة إذا كان التسجيل بحاجة لمراجعة.
  RealColumn get sessionScore => real().nullable()();
  RealColumn get aiScore => real().nullable()();

  /// S (الخطوة 3).
  RealColumn get smoothed => real().nullable()();
  IntColumn get sampleCount => integer()();
  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();
  TextColumn get configVersion => text()();
  DateTimeColumn get computedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LevelSnapshotRow')
class LevelSnapshots extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text().references(Learners, #id)();

  /// L (الخطوة 4).
  RealColumn get overall => real()();
  RealColumn get shown => real()();
  TextColumn get stageCode => text()();
  RealColumn get progressInStage => real().nullable()();

  /// low, normal
  TextColumn get confidence => text()();
  TextColumn get weakestDimension => text()();
  TextColumn get configVersion => text()();
  DateTimeColumn get computedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    AppSettings,
    Learners,
    Events,
    Recordings,
    RecordingData,
    SessionProgress,
    Cards,
    ReviewLogs,
    PendingEvaluations,
    MetricSamples,
    DimensionScores,
    LevelSnapshots,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// القاعدة الحقيقية على كل الأنظمة من سطر واحد:
  /// - أندرويد وiOS وويندوز وماك ولينكس: ملف SQLite في مجلد دعم التطبيق
  ///   (لا يمسحه النظام عند تنظيف الذاكرة المؤقتة).
  /// - المتصفح (ومنه الآيفون قبل بناء تطبيقه الأصلي): SQLite مترجمة إلى
  ///   WebAssembly، تحفظ في تخزين المتصفح الدائم.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'talaqa',
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory, setup: configureNativeSqlite),
      web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
    ),
  );

  @override
  /// 1: الأساس (المرحلة 0). 2: موضع الجلسة الجارية. 3: البطاقات والمراجعات.
  /// 5: حسابات الأسرة (أعمدة الحساب، ومعرّف البطاقة والإعدادات لكل متعلم).
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // سجل الأحداث يُضاف إليه فقط: لا تعديل (عدا syncedAt) ولا حذف.
      await customStatement('''
            CREATE TRIGGER events_append_only_update
            BEFORE UPDATE OF id, learner_id, type, payload, created_at, device_id ON events
            BEGIN SELECT RAISE(ABORT, 'events are append-only'); END;
          ''');
      await customStatement('''
            CREATE TRIGGER events_append_only_delete
            BEFORE DELETE ON events
            BEGIN SELECT RAISE(ABORT, 'events are append-only'); END;
          ''');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(sessionProgress);
      if (from < 3) {
        await m.createTable(cards);
        await m.createTable(reviewLogs);
      }
      if (from < 4) await m.createTable(recordingData);
      if (from < 5) {
        await m.addColumn(learners, learners.avatar);
        await m.addColumn(learners, learners.isParent);
        await m.addColumn(learners, learners.homeDeviceId);
        await m.addColumn(learners, learners.archived);
        // صاحب البيانات الحالية هو أحد الوالدين.
        await customStatement(
          'UPDATE learners SET is_parent = 1 WHERE id = (SELECT id FROM learners ORDER BY created_at LIMIT 1)',
        );
        // معرّف البطاقة مأخوذ من العبارة، فيتكرر بين أفراد الأسرة: يُسبق بمعرّف المتعلم.
        // المراجعات أولاً ثم البطاقات (المفاتيح الأجنبية لا تُفعَّل إلا بعد الترحيل).
        await customStatement(
          'UPDATE review_logs SET card_id = '
          '(SELECT learner_id FROM cards WHERE cards.id = review_logs.card_id) || \':\' || card_id',
        );
        await customStatement("UPDATE cards SET id = learner_id || ':' || id");
        // إعدادات المتعلم صارت لكل حساب: تُنسب القيم الحالية إلى صاحبها.
        await customStatement(
          "UPDATE app_settings SET key = key || '@' || "
          "(SELECT id FROM learners ORDER BY created_at LIMIT 1) "
          "WHERE key IN ('currentStage', 'speechRate.v2', 'reminderTime') "
          'AND EXISTS (SELECT 1 FROM learners)',
        );
      }
    },
    // المفاتيح الأجنبية على كل الأنظمة، ومنها المتصفح.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// إعدادات SQLite الأصلية لظروف الكهرباء المتقطعة:
/// WAL مع synchronous=FULL يجعل كل معاملة مكتملة محفوظة على القرص فعلاً.
/// (في المتصفح يدير drift طريقة الحفظ بنفسه.)
void configureNativeSqlite(CommonDatabase rawDb) {
  rawDb.execute('PRAGMA journal_mode = WAL;');
  rawDb.execute('PRAGMA synchronous = FULL;');
}
