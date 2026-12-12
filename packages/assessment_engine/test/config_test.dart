import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('ملف الإعدادات الحقيقي صالح ويغطي الأبعاد الستة', () {
    final cfg = loadRealConfig();
    expect(cfg.version, isNotEmpty);
    expect(cfg.metrics.length, 12);
    for (final d in Dimension.values) {
      expect(cfg.metricsFor(d), isNotEmpty, reason: d.key);
    }
    expect(cfg.metrics['pausesPerMin']!.higherIsBetter, isFalse);
    expect(cfg.metrics['speechRateWpm']!.higherIsBetter, isTrue);
    expect(cfg.fluency.fillers, contains('uh'));
    expect(cfg.confidence.windowDays, 14);
  });

  test('Dimension.fromKey', () {
    expect(Dimension.fromKey('range'), Dimension.range);
    expect(() => Dimension.fromKey('x'), throwsFormatException);
  });

  void expectInvalid(void Function(Map<String, dynamic> j) mutate) {
    final j = mutableConfigJson();
    mutate(j);
    expect(() => AssessmentConfig.fromJson(j), throwsFormatException);
  }

  group('إعدادات غير صالحة تُرفض برسالة', () {
    test('حقل مفقود', () => expectInvalid((j) => j.remove('version')));
    test('رقم في مكان نص', () => expectInvalid((j) => j['version'] = 3));
    test('كائن مفقود', () => expectInvalid((j) => j.remove('scale')));
    test('نص في مكان رقم', () => expectInvalid((j) => j['smoothingAlpha'] = 'x'));
    test('قائمة مفقودة', () => expectInvalid((j) => j.remove('stages')));
    test('عدد عتبات خاطئ',
        () => expectInvalid((j) => (j['metrics'] as Map)['mtld']['thresholds'] = [1, 2, 3]));
    test('عتبات غير رتيبة',
        () => expectInvalid((j) => (j['metrics'] as Map)['mtld']['thresholds'] = [1, 2, 2, 3, 4]));
    test('عتبة ليست رقماً',
        () => expectInvalid((j) => (j['metrics'] as Map)['mtld']['thresholds'] = [1, 2, 'x', 3, 4]));
    test('بُعد غير معروف',
        () => expectInvalid((j) => (j['metrics'] as Map)['mtld']['dimension'] = 'grammar'));
    test('بُعد بلا مؤشرات', () => expectInvalid((j) {
          final m = j['metrics'] as Map;
          m.removeWhere((k, v) => (v as Map)['dimension'] == 'coherence');
        }));
    test('أوزان لا مجموعها 1',
        () => expectInvalid((j) => (j['dimensionWeights'] as Map)['fluency'] = 0.5));
    test('وزن بُعد مفقود',
        () => expectInvalid((j) => (j['dimensionWeights'] as Map).remove('fluency')));
    test('وزن موضوعي خارج المدى',
        () => expectInvalid((j) => (j['objectiveWeight'] as Map)['coherence'] = 1.4));
    test('وزن موضوعي لبُعد غير معروف',
        () => expectInvalid((j) => (j['objectiveWeight'] as Map)['grammar'] = 0.5));
    test('معامل تنعيم صفر', () => expectInvalid((j) => j['smoothingAlpha'] = 0));
    test('مراحل غير مرتبة', () => expectInvalid((j) {
          final s = j['stages'] as List;
          final first = s.removeAt(1);
          s.add(first);
        }));
    test('أول مرحلة لا تبدأ من أدنى المقياس',
        () => expectInvalid((j) => ((j['stages'] as List)[0] as Map)['min'] = 1.5));
    test('عنصر قائمة ليس نصاً',
        () => expectInvalid((j) => (j['fluency'] as Map)['fillers'] = ['uh', 3]));
    test('عدد صحيح ليس صحيحاً',
        () => expectInvalid((j) => (j['confidence'] as Map)['windowDays'] = 14.5));
  });
}
