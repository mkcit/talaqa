// يعيد "المثال المحسوب الكامل" في وثيقة التطوير رقماً رقماً.
// متعلم في A2.2، تسجيل نقطة الفحص الشهرية.
import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  final cfg = loadRealConfig();
  List<double> t(String key) => cfg.metrics[key]!.thresholds;
  double level(String key, double raw) =>
      toLevelValue(raw, t(key), scaleMin: cfg.scaleMin);

  group('أولاً: مؤشرات الطلاقة', () {
    test('سرعة الكلام 88 كلمة/دقيقة = 2.77', () {
      expect(r2(level('speechRateWpm', 88)), 2.77);
    });
    test('طول المقطع المتصل 5.0 = 2.75', () {
      expect(r2(level('meanLengthOfRun', 5.0)), 2.75);
    });
    test('التوقفات 14 في الدقيقة (الأقل أفضل) = 2.67', () {
      expect(r2(level('pausesPerMin', 14)), 2.67);
    });
    test('المتوسط الموضوعي = 2.73', () {
      final mean = objectiveMean([
        level('speechRateWpm', 88),
        level('meanLengthOfRun', 5.0),
        level('pausesPerMin', 14),
      ]);
      expect(r2(mean), 2.73);
    });
  });

  group('ثانياً وثالثاً: الدمج والتنعيم', () {
    final objective = [
      level('speechRateWpm', 88),
      level('meanLengthOfRun', 5.0),
      level('pausesPerMin', 14),
    ];

    test('درجة البُعد مع تقدير Claude 3.0 بوزن 0.7 = 2.81', () {
      final w = cfg.objectiveWeightFor(Dimension.fluency);
      expect(w, 0.7);
      expect(r2(dimensionScore(objective, 3.0, w)), 2.81);
    });

    test('التنعيم من 2.60 بمعامل 0.3 = 2.66', () {
      final d = dimensionScore(objective, 3.0, cfg.objectiveWeightFor(Dimension.fluency));
      expect(r2(smooth(2.60, d, cfg.smoothingAlpha)), 2.66);
    });
  });

  group('رابعاً: المستوى الكلي', () {
    const s = {
      Dimension.fluency: 2.66,
      Dimension.range: 2.90,
      Dimension.interaction: 2.70,
      Dimension.accuracy: 2.40,
      Dimension.phonology: 2.50,
      Dimension.coherence: 2.80,
    };

    test('المجموع الموزون = 2.667 والمعروض 2.67', () {
      final r = overallLevel(s, cfg.dimensionWeights,
          weakestLinkMargin: cfg.weakestLinkMargin);
      expect(r.overall, closeTo(2.667, 1e-9));
      expect(r.shown, closeTo(2.667, 1e-9)); // سقف الحلقة الأضعف 2.90 لا يؤثر
      expect(r2(r.shown), 2.67);
    });

    test('المرحلة A2.2، والإنجاز 34%، وأضعف بُعد الدقة', () {
      final r = overallLevel(s, cfg.dimensionWeights,
          weakestLinkMargin: cfg.weakestLinkMargin);
      final reading = readLevel(r.shown, cfg);
      expect(reading.value, 2.67);
      expect(reading.stageCode, 'A2.2');
      expect((reading.progressInStage! * 100).round(), 34);
      expect(weakestDimension(s), Dimension.accuracy);
    });
  });
}
