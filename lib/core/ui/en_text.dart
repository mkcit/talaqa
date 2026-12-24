import 'package:material_ui/material_ui.dart';

/// نص إنجليزي معزول باتجاه من اليسار لليمين داخل الواجهة العربية، حتى لا
/// تتبعثر علامات الترقيم ("My name is ..." لا "... My name is").
/// ويُحاذى لليسار كما يُقرأ الإنجليزي، حتى داخل عمود عربي.
class EnText extends StatelessWidget {
  const EnText(this.text, {super.key, this.style, this.center = false});

  final String text;
  final TextStyle? style;

  /// في الوسط بدل اليسار (كلمة منفردة في بطاقة).
  final bool center;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        // في مساحة محدودة العرض يمتد إلى اليسار؛ في صف بلا حد يأخذ حجمه فقط.
        child: Align(
          alignment: center ? Alignment.center : Alignment.centerLeft,
          child: Text(text, style: style, textAlign: center ? TextAlign.center : TextAlign.left),
        ),
      );
}
