import 'package:material_ui/material_ui.dart';

/// عرض النافذة الذي يتحول عنده التخطيط من عمود واحد (الهاتف) إلى شريط
/// تنقل جانبي ولوحتين (الحاسوب واللوحي).
const wideLayoutMinWidth = 840.0;

/// الخط المضمّن في التطبيق (انظر pubspec.yaml).
const appFontFamily = 'IBMPlexSansArabic';

/// أصغر حجم لنص الواجهة العربية (NFR-15).
const _bodySize = 16.0;

/// لون هادئ مريح للعين؛ الأحمر يبقى للخطأ الفعلي فقط.
const _seed = Color(0xFF2E7D6B);

ThemeData buildTheme(Brightness brightness) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
    fontFamily: appFontFamily,
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: _bodySize),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: _bodySize + 1),
    ),
  );
}
