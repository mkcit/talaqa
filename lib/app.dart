import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/ui/strings.dart';
import 'core/ui/theme.dart';
import 'features/shell/adaptive_shell.dart';

/// جذر التطبيق: عربي فقط، فيصبح الاتجاه من اليمين لليسار تلقائياً في كل
/// الودجات، بما فيها الجداول وأشرطة التنقل.
class TalaqaApp extends StatelessWidget {
  const TalaqaApp({super.key});

  static const locale = Locale('ar');

  /// ترجمات Material و Cupertino والودجات العامة إلى العربية.
  static const localizationsDelegates = [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: S.appName,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [locale],
        localizationsDelegates: localizationsDelegates,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const AdaptiveShell(),
      );
}
