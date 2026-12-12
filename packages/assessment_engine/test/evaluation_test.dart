import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> good({String id = 'rec-1'}) => jsonDecode(jsonEncode(<String, dynamic>{
      'itemId': id,
      'wordCount': 120,
      'clauseCount': 20,
      'errorFreeClauses': 13,
      'asUnits': 15,
      'interactionMoves': 3,
      'discourseMarkers': ['but', 'so', 'then'],
      'errors': [
        {'type': 'grammar', 'original': 'I am live in Gaza', 'correction': 'I live in Gaza', 'explanation_ar': 'لا نستعمل am مع الفعل', 'severity': 'major', 'asrSuspect': false},
        {'type': 'missing_word', 'original': 'I go school', 'correction': 'I go to school', 'explanation_ar': 'نحتاج to', 'severity': 'minor', 'asrSuspect': false},
        {'type': 'vocabulary', 'original': 'I life here', 'correction': 'I live here', 'explanation_ar': 'ربما خطأ تحويل', 'severity': 'minor', 'asrSuspect': true},
      ],
      'dimensionEstimates': {
        for (final d in ['fluency', 'accuracy', 'range', 'interaction', 'coherence']) d: {'score': 2.4, 'reason_ar': 'سبب'},
      },
      'rubricScores': [
        {'criterion': 'المحتوى', 'score': 3},
      ],
      'targetChunksUsed': ['Nice to meet you'],
      'feedback_ar': {
        'strengths': ['جمل واضحة', '', 'نطق جيد'],
        'topErrors': [0, 1],
        'suggestedChunk': {'en': 'By the way', 'ar': 'بالمناسبة'},
      },
    })) as Map<String, dynamic>;

String fenced(Object json) => 'إليك التقييم:\n```json\n${const JsonEncoder.withIndent('  ').convert(json)}\n```\nبالتوفيق!';

void main() {
  group('نص التعليمات', () {
    final template = File('../../assets/prompts/evaluator.txt').readAsStringSync();
    const item = EvalItem(
      itemId: 'rec-7',
      stageCode: 'A2.1',
      taskPrompt: 'Introduce yourself',
      targetChunks: ['Nice to meet you', "I'm from ..."],
      transcript: '  hello my name is Mohammed [pause 1.2s] I am from Gaza  ',
      rubric: 'المحتوى، الدقة',
    );

    test('كل العناصر بمعرّفاتها، والمخطط، وبلا رموز متبقية', () {
      final p = buildEvaluatorPrompt(template, [item, const EvalItem(itemId: 'rec-8', stageCode: 'A2.1', taskPrompt: 't', targetChunks: [], transcript: 'x', rubric: 'r')]);
      expect(p, contains('itemId: rec-7'));
      expect(p, contains('itemId: rec-8'));
      expect(p, contains('--- العنصر 2 ---'));
      expect(p, contains('Nice to meet you | I\'m from ...'));
      expect(p, contains('العبارات المستهدفة: -'));
      expect(p, contains('[pause 1.2s]'));
      expect(p, contains('"dimensionEstimates"'));
      expect(p, isNot(contains('{schema}')));
      expect(p, isNot(contains('{items}')));
      expect(p, contains('مصفوفة JSON واحدة'));
    });

    test('بلا عناصر: خطأ', () {
      expect(() => buildEvaluatorPrompt(template, []), throwsArgumentError);
    });
  });

  group('استخراج JSON', () {
    test('من كتلة كود، أو نص حر، أو لا شيء', () {
      expect(extractJson('```json\n[{"a":1}]\n```'), '[{"a":1}]');
      expect(extractJson('```\n{"a":1}\n```'), '{"a":1}');
      expect(extractJson('النتيجة: {"a": {"b": 2}} شكراً'), '{"a": {"b": 2}}');
      expect(extractJson('لا شيء هنا'), isNull);
      expect(extractJson('} {'), isNull);
    });
  });

  group('قراءة النتيجة والتحقق منها', () {
    test('كائن واحد داخل كتلة كود', () {
      final r = parseEvaluatorOutput(fenced(good()));
      expect(r.ok, isTrue, reason: r.problems.join('\n'));
      final e = r.results.single;
      expect(e.itemId, 'rec-1');
      expect(e.errors, hasLength(3));
      expect(e.countedErrors, hasLength(2), reason: 'خطأ التحويل الآلي لا يُحسب');
      expect(e.errors.first.type, EvalErrorType.grammar);
      expect(e.errors[1].type, EvalErrorType.missingWord);
      expect(e.errors.first.major, isTrue);
      expect(e.dimensions[Dimension.fluency]!.score, 2.4);
      expect(e.dimensions.keys, evaluatedDimensions);
      expect(e.rubricScores, {'المحتوى': 3});
      expect(e.strengths, ['جمل واضحة', 'نطق جيد'], reason: 'النصوص الفارغة تُهمل');
      expect(e.topErrorList.map((x) => x.correction), ['I live in Gaza', 'I go to school']);
      expect(e.suggestedEn, 'By the way');
      expect(e.suggestedAr, 'بالمناسبة');
      expect(e.raw['itemId'], 'rec-1');
    });

    test('مصفوفة (التجميع اليومي)', () {
      final r = parseEvaluatorOutput(fenced([good(id: 'a'), good(id: 'b')]));
      expect(r.results.map((x) => x.itemId), ['a', 'b']);
    });

    test('نص ليس JSON أو بلا JSON: سبب واضح', () {
      expect(parseEvaluatorOutput('مرحبا').problems.single, contains('لم أجد JSON'));
      expect(parseEvaluatorOutput('```json\n{"itemId": "a",, }\n```').problems.single, contains('ليس JSON صالحاً'));
      expect(parseEvaluatorOutput('[1]').problems.single, contains('ليس كائن'));
    });

    test('أخطاء الحقول تُجمع كلها بأسمائها، ولا يُقبل شيء', () {
      final bad = good()
        ..['wordCount'] = -3
        ..['errorFreeClauses'] = 25
        ..['discourseMarkers'] = 'but'
        ..remove('itemId');
      (bad['dimensionEstimates'] as Map)['accuracy'] = {'score': 7};
      (bad['errors'] as List).add({'type': 'spelling', 'severity': 'huge', 'asrSuspect': 'no'});
      (bad['errors'] as List).add('x');
      (bad['feedback_ar'] as Map)['topErrors'] = [0, 9];
      bad['rubricScores'] = [{'criterion': ''}];
      final r = parseEvaluatorOutput(fenced(bad));
      expect(r.ok, isFalse);
      expect(r.results, isEmpty);
      final all = r.problems.join('\n');
      for (final s in ['itemId', 'wordCount', 'errorFreeClauses (25)', 'discourseMarkers', 'الدقة', 'type غير معروف', 'severity', 'asrSuspect', 'errors[3].original', 'errors[4] ليس', 'topErrors يشير', 'rubricScores[0]']) {
        expect(all, contains(s));
      }
    });

    test('حقول ناقصة كلياً وأنواع خاطئة', () {
      final bad = good()
        ..['errors'] = 'none'
        ..['dimensionEstimates'] = null
        ..['rubricScores'] = 'x'
        ..['feedback_ar'] = null
        ..['wordCount'] = 2.5;
      final all = parseEvaluatorOutput(fenced(bad)).problems.join('\n');
      for (final s in ['errors يجب', 'dimensionEstimates مفقود', 'rubricScores يجب', 'feedback_ar مفقود', 'wordCount']) {
        expect(all, contains(s));
      }
      final b2 = good();
      (b2['feedback_ar'] as Map)['topErrors'] = ['x'];
      expect(parseEvaluatorOutput(fenced(b2)).problems.single, contains('قائمة أرقام'));
    });

    test('عناصر مكررة أو اختيارية غائبة', () {
      final dup = parseEvaluatorOutput(fenced([good(id: 'a'), good(id: 'a')]));
      expect(dup.problems.single, contains('مكرر'));
      final lean = good()
        ..remove('rubricScores')
        ..remove('targetChunksUsed');
      (lean['errors'] as List).removeAt(2);
      ((lean['errors'] as List).first as Map).remove('asrSuspect');
      (lean['feedback_ar'] as Map)
        ..remove('topErrors')
        ..['suggestedChunk'] = {'en': ' ', 'ar': 3};
      final r = parseEvaluatorOutput(fenced(lean));
      expect(r.ok, isTrue, reason: r.problems.join('\n'));
      final e = r.results.single;
      expect(e.rubricScores, isEmpty);
      expect(e.targetChunksUsed, isEmpty);
      expect(e.errors.first.asrSuspect, isFalse);
      expect(e.topErrors, isEmpty);
      expect(e.suggestedEn, isNull);
      expect(e.suggestedAr, isNull);
    });
  });

  group('المؤشرات من العدّ', () {
    test('بالمعادلات، دون أخطاء التحويل الآلي', () {
      final e = parseEvaluatorOutput(fenced(good())).results.single;
      final m = metricsFromEvaluation(e, durationSec: 150);
      expect(m['errorsPer100Words'], closeTo(2 * 100 / 120, 1e-9));
      expect(m['errorFreeClausePct'], 65);
      expect(m['meanAsUnitLength'], 8);
      expect(m['discourseMarkersPer200Words'], 5);
      expect(m['interactionMovesPer5Min'], 6);
      final config = AssessmentConfig.fromJson(jsonDecode(File('../../assets/config/assessment.config.json').readAsStringSync()) as Map<String, dynamic>);
      for (final k in m.keys) {
        expect(config.metrics, contains(k), reason: 'كل مؤشر له عتبات في الإعدادات');
      }
    });

    test('ما لا يُحسب لا يظهر', () {
      final zero = good()
        ..['wordCount'] = 0
        ..['clauseCount'] = 0
        ..['errorFreeClauses'] = 0
        ..['asUnits'] = 0;
      final e = parseEvaluatorOutput(fenced(zero)).results.single;
      expect(metricsFromEvaluation(e), isEmpty);
      expect(metricsFromEvaluation(e, durationSec: 0), isEmpty);
    });
  });

  test('مطابقة النتائج بالعناصر المنتظرة', () {
    final rs = parseEvaluatorOutput(fenced([good(id: 'a'), good(id: 'z')])).results;
    final m = matchResults(rs, ['a', 'b']);
    expect(m.unknown, ['z']);
    expect(m.missing, ['b']);
  });
}
