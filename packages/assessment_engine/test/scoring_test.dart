import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  final cfg = loadRealConfig();

  group('dimensionScore', () {
    test('بلا تقدير Claude = متوسط المؤشرات الموضوعية (حالة النطق)', () {
      expect(dimensionScore([2.0, 3.0], null, 0.7), 2.5);
    });
    test('بلا مؤشرات موضوعية = تقدير Claude', () {
      expect(dimensionScore([], 3.2, 0.7), 3.2);
    });
    test('بلا أي مدخل خطأ', () {
      expect(() => dimensionScore([], null, 0.7), throwsArgumentError);
    });
    test('وزن خارج [0، 1] خطأ', () {
      expect(() => dimensionScore([2.0], 3.0, 1.5), throwsArgumentError);
      expect(() => dimensionScore([2.0], 3.0, -0.1), throwsArgumentError);
    });
    test('التماسك يأخذ الوزن 0.5', () {
      expect(cfg.objectiveWeightFor(Dimension.coherence), 0.5);
      expect(dimensionScore([2.0], 3.0, cfg.objectiveWeightFor(Dimension.coherence)), 2.5);
    });
    test('objectiveMean لقائمة فارغة خطأ', () {
      expect(() => objectiveMean([]), throwsArgumentError);
    });
  });

  group('scoreDimensionSession', () {
    test('اختلاف أكثر من مستوى كامل: بحاجة لمراجعة ولا درجة', () {
      final r = scoreDimensionSession(
          dimension: Dimension.fluency, objectiveLevels: [2.0], ai: 3.5, config: cfg);
      expect(r.needsReview, isTrue);
      expect(r.score, isNull);
      expect(r.objectiveMean, 2.0);
    });
    test('اختلاف مستوى كامل بالضبط مقبول', () {
      final r = scoreDimensionSession(
          dimension: Dimension.fluency, objectiveLevels: [2.0], ai: 3.0, config: cfg);
      expect(r.needsReview, isFalse);
      expect(r.score, closeTo(2.3, 1e-12));
    });
    test('بلا تقدير Claude', () {
      final r = scoreDimensionSession(
          dimension: Dimension.phonology, objectiveLevels: [2.4, 2.6], ai: null, config: cfg);
      expect(r.needsReview, isFalse);
      expect(r.score, closeTo(2.5, 1e-12));
    });
    test('تقدير Claude وحده', () {
      final r = scoreDimensionSession(
          dimension: Dimension.accuracy, objectiveLevels: [], ai: 2.2, config: cfg);
      expect(r.objectiveMean, isNull);
      expect(r.score, 2.2);
    });
  });

  group('smooth', () {
    test('أول جلسة تأخذ الدرجة كما هي', () {
      expect(smooth(null, 2.8, 0.3), 2.8);
    });
    test('معامل خارج (0، 1] خطأ', () {
      expect(() => smooth(2.0, 3.0, 0), throwsArgumentError);
      expect(() => smooth(2.0, 3.0, 1.2), throwsArgumentError);
    });
    test('معامل 1 يساوي الدرجة الجديدة', () {
      expect(smooth(2.0, 3.0, 1), 3.0);
    });
  });

  group('overallLevel وقاعدة الحلقة الأضعف', () {
    Map<Dimension, double> all(double v) => {for (final d in Dimension.values) d: v};

    test('بُعد ضعيف جداً يحدّ المستوى المعروض', () {
      final s = all(4.0)..[Dimension.accuracy] = 2.0;
      final r = overallLevel(s, cfg.dimensionWeights,
          weakestLinkMargin: cfg.weakestLinkMargin);
      expect(r.overall, closeTo(3.7, 1e-9));
      expect(r.shown, closeTo(2.5, 1e-9));
    });
    test('بُعد مفقود خطأ', () {
      final s = all(3.0)..remove(Dimension.coherence);
      expect(
          () => overallLevel(s, cfg.dimensionWeights,
              weakestLinkMargin: cfg.weakestLinkMargin),
          throwsArgumentError);
    });
    test('وزن مفقود خطأ', () {
      final w = Map<Dimension, double>.of(cfg.dimensionWeights)..remove(Dimension.range);
      expect(() => overallLevel(all(3.0), w, weakestLinkMargin: 0.5), throwsArgumentError);
    });
  });

  group('readLevel', () {
    test('بداية المرحلة بالضبط', () {
      final r = readLevel(3.0, cfg);
      expect(r.stageCode, 'B1.1');
      expect(r.progressInStage, 0.0);
    });
    test('A1 تحت 2.0', () {
      expect(readLevel(1.4, cfg).stageCode, 'A1');
    });
    test('C1 بلا نسبة إنجاز', () {
      final r = readLevel(5.0, cfg);
      expect(r.stageCode, 'C1');
      expect(r.progressInStage, isNull);
    });
    test('يُقرَّب للعرض قبل تحديد المرحلة: 2.497 تُعرض 2.50 = A2.2', () {
      final r = readLevel(2.497, cfg);
      expect(r.value, 2.5);
      expect(r.stageCode, 'A2.2');
    });
  });

  group('الثقة', () {
    test('أقل من 3 عينات = منخفضة', () {
      expect(
          assessConfidence(samplesInWindow: 2, speechMinutesInWindow: 9, config: cfg.confidence),
          Confidence.low);
    });
    test('أقل من 5 دقائق كلام = منخفضة', () {
      expect(
          assessConfidence(samplesInWindow: 6, speechMinutesInWindow: 4.5, config: cfg.confidence),
          Confidence.low);
    });
    test('كافية = عادية', () {
      expect(
          assessConfidence(samplesInWindow: 3, speechMinutesInWindow: 5, config: cfg.confidence),
          Confidence.normal);
    });
  });
}
