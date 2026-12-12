import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

void main() {
  const up = [40.0, 65.0, 95.0, 120.0, 145.0]; // الأعلى أفضل
  const down = [25.0, 18.0, 12.0, 8.0, 5.0]; // الأقل أفضل
  double lv(double raw, List<double> t) => toLevelValue(raw, t, scaleMin: 1.0);

  group('الحدود والعتبات', () {
    test('القيمة عند عتبة المستوى تساوي رقمه بالضبط', () {
      expect(lv(40, up), 1.0);
      expect(lv(65, up), 2.0);
      expect(lv(120, up), 4.0);
      expect(lv(18, down), 2.0);
    });
    test('تحت عتبة A1 تُحصر عند 1.0', () {
      expect(lv(10, up), 1.0);
      expect(lv(60, down), 1.0);
    });
    test('عند عتبة C1 أو بعدها تُحصر عند 5.0', () {
      expect(lv(145, up), 5.0);
      expect(lv(300, up), 5.0);
      expect(lv(5, down), 5.0);
      expect(lv(0, down), 5.0);
    });
    test('منتصف المسافة بين مستويين', () {
      expect(lv(107.5, up), closeTo(3.5, 1e-12));
      expect(lv(10, down), closeTo(3.5, 1e-12));
    });
    test('مؤشر يبدأ من الصفر (الحركات التفاعلية)', () {
      const moves = [0.0, 2.0, 4.0, 7.0, 10.0];
      expect(lv(0, moves), 1.0);
      expect(lv(1, moves), 1.5);
    });
    test('مقياس يبدأ من رقم آخر', () {
      expect(toLevelValue(65, up, scaleMin: 0), 1.0);
    });
  });

  group('مدخلات غير صالحة', () {
    test('قيمة ليست رقماً', () {
      expect(() => lv(double.nan, up), throwsArgumentError);
      expect(() => lv(double.infinity, up), throwsArgumentError);
    });
    test('عتبات غير رتيبة تماماً', () {
      expect(() => lv(50, [1, 2, 2, 3, 4]), throwsArgumentError);
      expect(() => lv(50, [1, 3, 2, 4, 5]), throwsArgumentError);
    });
    test('أقل من عتبتين', () {
      expect(() => lv(50, [1]), throwsArgumentError);
    });
  });
}
