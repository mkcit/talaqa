import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/platform/web_env.dart';

void main() {
  // على الويب: يُطلب من المتصفح ألا يحذف بيانات المتعلم (تقدّمه وتسجيلاته).
  platformEnv.keepDataPersistent();
  runApp(const ProviderScope(child: TalaqaApp()));
}
