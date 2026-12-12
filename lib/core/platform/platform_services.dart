import 'package:flutter/foundation.dart';

/// كل ما يختلف بين الأنظمة يمر من هنا، وبقية الكود لا يعرف على أي جهاز يعمل.
/// ستُضاف هنا لاحقاً: مسار نماذج Whisper، والأذونات، والإشعارات.
///
/// لا يستورد dart:io، حتى يعمل الكود نفسه في المتصفح أيضاً.
abstract interface class PlatformServices {
  String get platformLabelAr;
  bool get isDesktop;
  bool get isWeb;
}

class DefaultPlatformServices implements PlatformServices {
  const DefaultPlatformServices({this.web = kIsWeb, this.platform});

  final bool web;

  /// للاختبار فقط؛ الافتراضي نظام الجهاز الحالي.
  final TargetPlatform? platform;

  TargetPlatform get _target => platform ?? defaultTargetPlatform;

  @override
  bool get isWeb => web;

  @override
  String get platformLabelAr {
    final os = switch (_target) {
      TargetPlatform.android => 'أندرويد',
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.windows => 'ويندوز',
      TargetPlatform.macOS => 'ماك',
      TargetPlatform.linux => 'لينكس',
      TargetPlatform.fuchsia => 'فوشيا',
    };
    return web ? 'متصفح على $os' : os;
  }

  @override
  bool get isDesktop =>
      !web &&
      (_target == TargetPlatform.windows ||
          _target == TargetPlatform.macOS ||
          _target == TargetPlatform.linux);
}
