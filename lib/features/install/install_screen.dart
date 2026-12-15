import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/strings.dart';

/// خطوات تثبيت نسخة الويب على الشاشة الرئيسية. المثبّتة تفتح كتطبيق مستقل،
/// والأهم أن سفاري لا يحذف بياناتها إذا لم تُفتح أياماً.
class InstallScreen extends StatelessWidget {
  const InstallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iphoneFirst = defaultTargetPlatform == TargetPlatform.iOS;
    final sections = [
      (S.installIphone, Icons.phone_iphone_rounded, S.installIphoneSteps),
      (S.installWindows, Icons.laptop_windows_rounded, S.installWindowsSteps),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text(S.installTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const Text(S.installWhy),
            const SizedBox(height: 12),
            for (final (title, icon, steps) in iphoneFirst ? sections : sections.reversed)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                    Row(spacing: 8, children: [Icon(icon), Text(title, style: theme.textTheme.titleMedium)]),
                    for (final (i, step) in steps.indexed) Text('${i + 1}. $step'),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            Text(S.installSync, style: theme.textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}
