import 'dart:convert';
import 'dart:io';

import 'package:assessment_engine/assessment_engine.dart';

/// ملف الإعدادات الحقيقي الذي يستخدمه التطبيق، لا نسخة خاصة بالاختبار.
const realConfigPath = '../../assets/config/assessment.config.json';

Map<String, dynamic> loadRealConfigJson() =>
    jsonDecode(File(realConfigPath).readAsStringSync()) as Map<String, dynamic>;

AssessmentConfig loadRealConfig() => AssessmentConfig.fromJson(loadRealConfigJson());

/// نسخة عميقة قابلة للتعديل لاختبار حالات الخطأ.
Map<String, dynamic> mutableConfigJson() =>
    jsonDecode(jsonEncode(loadRealConfigJson())) as Map<String, dynamic>;

/// تقريب كما يُعرض للمتعلم.
double r2(double v) => roundForDisplay(v, 2);
