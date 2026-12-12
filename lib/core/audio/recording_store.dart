import 'package:assessment_engine/assessment_engine.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import '../db/event_log.dart';
import 'audio_services.dart';

abstract final class RecordingEvents {
  static const saved = 'recording_saved';
}

/// يحفظ المحاولة ومؤشراتها. المؤشرات التي لها عتبات في assessment.config.json
/// تُحوَّل إلى رقم مستوى وتُحفظ في MetricSamples؛ الباقي يبقى في الحدث فقط.
abstract interface class RecordingStore {
  Future<String> save({
    required String contextType,
    required String contextId,
    required Take take,
    Map<String, double> metrics,
    Map<String, Object?> extra,
  });
}

class DriftRecordingStore implements RecordingStore {
  DriftRecordingStore(this._db, this._log, this._learnerId, this._assessment);
  final AppDatabase _db;
  final EventLog _log;
  final String _learnerId;
  final AssessmentConfig _assessment;
  static const _uuid = Uuid();

  @override
  Future<String> save({
    required String contextType,
    required String contextId,
    required Take take,
    Map<String, double> metrics = const {},
    Map<String, Object?> extra = const {},
  }) async {
    final id = _uuid.v4();
    // NaN واللانهاية لا تُحفظ في أي مكان: لا معنى لها، وتكسر ترميز JSON للحدث.
    final valid = {for (final e in metrics.entries) if (e.value.isFinite) e.key: e.value};
    final device = await _log.deviceId();
    await _db.transaction(() async {
      await _db.into(_db.recordings).insert(RecordingsCompanion.insert(
            id: id,
            learnerId: _learnerId,
            contextType: contextType,
            contextId: contextId,
            filePath: 'db',
            codec: take.wav == null ? 'none' : 'wav/pcm16/16k',
            durationSec: take.durationSec,
            deviceId: device,
            createdAt: DateTime.now().toUtc(),
          ));
      await _db.into(_db.recordingData).insert(RecordingDataCompanion.insert(
            recordingId: id,
            wav: Value(take.wav),
            transcript: Value(take.transcript),
            engine: take.engine,
          ));
      await insertMetricSamples(_db, id, valid, _assessment);
      await _log.append(learnerId: _learnerId, type: RecordingEvents.saved, payload: {
        'recordingId': id,
        'contextType': contextType,
        'contextId': contextId,
        'durationSec': take.durationSec,
        'engine': take.engine,
        'transcript': take.transcript,
        'firstWordSec': take.firstWordSec,
        'metrics': valid,
        ...extra,
      });
    });
    return id;
  }
}

/// يحفظ المؤشرات المعروفة في الإعدادات مع رقم المستوى المقابل. المؤشر المجهول
/// أو غير الرقمي يُتجاهل. يُستدعى داخل معاملة المستدعي.
Future<void> insertMetricSamples(
  AppDatabase db,
  String recordingId,
  Map<String, double> metrics,
  AssessmentConfig config, {
  Uuid uuid = const Uuid(),
}) async {
  for (final MapEntry(:key, :value) in metrics.entries) {
    final spec = config.metrics[key];
    if (spec == null || !value.isFinite) continue;
    await db.into(db.metricSamples).insert(MetricSamplesCompanion.insert(
          id: uuid.v4(),
          recordingId: recordingId,
          metricKey: key,
          rawValue: value,
          levelValue: toLevelValue(value, spec.thresholds, scaleMin: config.scaleMin),
          configVersion: config.version,
        ));
  }
}
