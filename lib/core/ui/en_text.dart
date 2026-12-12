import 'package:material_ui/material_ui.dart';

/// نص إنجليزي معزول باتجاه من اليسار لليمين داخل الواجهة العربية، حتى لا
/// تتبعثر علامات الترقيم ("My name is ..." لا "... My name is").
class EnText extends StatelessWidget {
  const EnText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: style),
      );
}
