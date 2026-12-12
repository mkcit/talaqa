import 'dimension.dart';
import 'level_value.dart';

/// مؤشر موضوعي واحد وعتباته (قيمة بداية كل مستوى من A1 إلى C1).
class MetricSpec {
  const MetricSpec({
    required this.key,
    required this.dimension,
    required this.source,
    required this.thresholds,
  });

  final String key;
  final Dimension dimension;
  final String source;
  final List<double> thresholds;

  bool get higherIsBetter => thresholds.last > thresholds.first;
}

/// بداية مرحلة على المقياس الرقمي (A2.1 تبدأ من 2.0 وهكذا).
class StageBand {
  const StageBand({required this.code, required this.min});
  final String code;
  final double min;
}

class FluencyConfig {
  const FluencyConfig({
    required this.pauseThresholdSec,
    required this.fillers,
    required this.l1Intrusions,
  });
  final double pauseThresholdSec;
  final Set<String> fillers;
  final Set<String> l1Intrusions;
}

class ConfidenceConfig {
  const ConfidenceConfig({
    required this.windowDays,
    required this.minSamples,
    required this.minSpeechMinutes,
  });
  final int windowDays;
  final int minSamples;
  final double minSpeechMinutes;
}

/// محتوى `assessment.config.json` بعد التحقق منه.
///
/// يُرفض الملف كله برسالة [FormatException] عربية إذا كان فيه خطأ، حتى لا
/// يُحسب أي مستوى بإعدادات ناقصة.
class AssessmentConfig {
  const AssessmentConfig({
    required this.version,
    required this.scaleMin,
    required this.scaleMax,
    required this.displayDecimals,
    required this.stages,
    required this.metrics,
    required this.dimensionWeights,
    required this.objectiveWeightDefault,
    required this.objectiveWeightOverrides,
    required this.smoothingAlpha,
    required this.weakestLinkMargin,
    required this.aiDisagreementThreshold,
    required this.fluency,
    required this.confidence,
  });

  final String version;
  final double scaleMin;
  final double scaleMax;
  final int displayDecimals;
  final List<StageBand> stages;
  final Map<String, MetricSpec> metrics;
  final Map<Dimension, double> dimensionWeights;
  final double objectiveWeightDefault;
  final Map<Dimension, double> objectiveWeightOverrides;
  final double smoothingAlpha;
  final double weakestLinkMargin;
  final double aiDisagreementThreshold;
  final FluencyConfig fluency;
  final ConfidenceConfig confidence;

  /// الوزن w للبُعد في الخطوة 2.
  double objectiveWeightFor(Dimension d) => objectiveWeightOverrides[d] ?? objectiveWeightDefault;

  List<MetricSpec> metricsFor(Dimension d) =>
      [for (final m in metrics.values) if (m.dimension == d) m];

  factory AssessmentConfig.fromJson(Map<String, dynamic> json) {
    final scale = _map(json, 'scale');
    final scaleMin = _num(scale, 'min');
    final scaleMax = _num(scale, 'max');
    final levelCount = (scaleMax - scaleMin).round() + 1;

    // المراحل: مرتبة تصاعدياً، وأولها يبدأ من أدنى المقياس.
    final stages = <StageBand>[
      for (final s in _list(json, 'stages'))
        StageBand(code: _str(_asMap(s, 'stages[]'), 'code'), min: _num(_asMap(s, 'stages[]'), 'min')),
    ];
    if (stages.isEmpty || stages.first.min != scaleMin) {
      throw const FormatException('أول مرحلة يجب أن تبدأ من أدنى المقياس');
    }
    for (var i = 1; i < stages.length; i++) {
      if (stages[i].min <= stages[i - 1].min) {
        throw FormatException('المراحل غير مرتبة تصاعدياً عند "${stages[i].code}"');
      }
    }

    // المؤشرات: لكل مؤشر عدد عتبات يساوي عدد المستويات، ورتيبة تماماً.
    final metrics = <String, MetricSpec>{};
    _map(json, 'metrics').forEach((key, value) {
      final m = _asMap(value, 'metrics.$key');
      final thresholds = [
        for (final t in _list(m, 'thresholds'))
          if (t is num) t.toDouble() else throw FormatException('عتبة غير رقمية في "$key"'),
      ];
      if (thresholds.length != levelCount) {
        throw FormatException('المؤشر "$key" يحتاج $levelCount عتبات');
      }
      try {
        checkThresholds(thresholds);
      } on ArgumentError {
        throw FormatException('عتبات المؤشر "$key" غير رتيبة تماماً');
      }
      metrics[key] = MetricSpec(
        key: key,
        dimension: Dimension.fromKey(_str(m, 'dimension')),
        source: _str(m, 'source'),
        thresholds: List.unmodifiable(thresholds),
      );
    });
    for (final d in Dimension.values) {
      if (!metrics.values.any((m) => m.dimension == d)) {
        throw FormatException('بُعد ${d.labelAr} بلا أي مؤشر');
      }
    }

    // أوزان الأبعاد: كل الأبعاد موجودة ومجموعها 1.
    final weightsJson = _map(json, 'dimensionWeights');
    final weights = <Dimension, double>{
      for (final d in Dimension.values) d: _num(weightsJson, d.key),
    };
    final sum = weights.values.fold(0.0, (a, b) => a + b);
    if ((sum - 1).abs() > _epsilon) {
      throw FormatException('مجموع أوزان الأبعاد $sum وليس 1');
    }

    // الوزن w: قيمة افتراضية واستثناءات لكل بُعد، كلها بين 0 و1.
    final ow = _map(json, 'objectiveWeight');
    final owDefault = _unit(_num(ow, 'default'), 'objectiveWeight.default');
    final overrides = <Dimension, double>{};
    for (final key in ow.keys.where((k) => k != 'default')) {
      overrides[Dimension.fromKey(key)] = _unit(_num(ow, key), 'objectiveWeight.$key');
    }

    final alpha = _num(json, 'smoothingAlpha');
    if (alpha <= 0 || alpha > 1) {
      throw const FormatException('smoothingAlpha يجب أن يكون في (0، 1]');
    }

    final fl = _map(json, 'fluency');
    final conf = _map(json, 'confidence');

    return AssessmentConfig(
      version: _str(json, 'version'),
      scaleMin: scaleMin,
      scaleMax: scaleMax,
      displayDecimals: _int(json, 'displayDecimals'),
      stages: List.unmodifiable(stages),
      metrics: Map.unmodifiable(metrics),
      dimensionWeights: Map.unmodifiable(weights),
      objectiveWeightDefault: owDefault,
      objectiveWeightOverrides: Map.unmodifiable(overrides),
      smoothingAlpha: alpha,
      weakestLinkMargin: _num(json, 'weakestLinkMargin'),
      aiDisagreementThreshold: _num(json, 'aiDisagreementThreshold'),
      fluency: FluencyConfig(
        pauseThresholdSec: _num(fl, 'pauseThresholdSec'),
        fillers: _stringSet(fl, 'fillers'),
        l1Intrusions: _stringSet(fl, 'l1Intrusions'),
      ),
      confidence: ConfidenceConfig(
        windowDays: _int(conf, 'windowDays'),
        minSamples: _int(conf, 'minSamples'),
        minSpeechMinutes: _num(conf, 'minSpeechMinutes'),
      ),
    );
  }
}

/// سماحية حسابية لمقارنة الأعداد العشرية، لا عتبة تربوية.
const _epsilon = 1e-9;

Map<String, dynamic> _asMap(Object? v, String where) {
  if (v is Map<String, dynamic>) return v;
  throw FormatException('"$where" يجب أن يكون كائناً');
}

Map<String, dynamic> _map(Map<String, dynamic> j, String k) => _asMap(j[k], k);

List<dynamic> _list(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is List) return v;
  throw FormatException('الحقل "$k" مفقود أو ليس قائمة');
}

String _str(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is String && v.isNotEmpty) return v;
  throw FormatException('الحقل "$k" مفقود أو ليس نصاً');
}

double _num(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is num) return v.toDouble();
  throw FormatException('الحقل "$k" مفقود أو ليس رقماً');
}

int _int(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is int) return v;
  throw FormatException('الحقل "$k" مفقود أو ليس عدداً صحيحاً');
}

double _unit(double v, String where) {
  if (v < 0 || v > 1) throw FormatException('"$where" يجب أن يكون بين 0 و1');
  return v;
}

Set<String> _stringSet(Map<String, dynamic> j, String k) => {
      for (final v in _list(j, k))
        if (v is String) v else throw FormatException('عنصر غير نصي في "$k"'),
    };
