import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/ui/theme.dart';
import 'kids_data.dart';

/// ألوان شاشة الأطفال من لون الموضوع نفسه، في الوضعين الفاتح والداكن.
ThemeData kidsTheme(BuildContext context, [int colour = 0xFF2E9E8F]) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Color(colour), brightness: Theme.of(context).brightness),
    fontFamily: appFontFamily,
  );
  return base.copyWith(scaffoldBackgroundColor: base.colorScheme.surfaceContainerLow);
}

/// صورة كلمة. «n:3» تُرسم ثلاث تفاحات، فيعدّها الطفل.
class KidsPicture extends StatelessWidget {
  const KidsPicture(this.img, {super.key, required this.size});
  final String img;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!img.startsWith('n:')) {
      return Image.asset(
        'assets/kids/img/$img.webp',
        width: size,
        height: size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
    }
    final n = int.parse(img.substring(2));
    final columns = n == 1 ? 1 : (n <= 4 ? 2 : (n <= 9 ? 3 : 4));
    final cell = size / max(columns, (n / columns).ceil());
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [for (var i = 0; i < n; i++) KidsPicture('food_apple', size: cell * .98)],
        ),
      ),
    );
  }
}

/// بطاقة تنبض عند اللمس. الحركة تتوقف إن طلب الجهاز تقليلها.
class KidsTap extends StatefulWidget {
  const KidsTap({super.key, required this.onTap, required this.child, required this.label, this.radius = 28});
  final VoidCallback? onTap;
  final Widget child;
  final String label;
  final double radius;

  @override
  State<KidsTap> createState() => _KidsTapState();
}

class _KidsTapState extends State<KidsTap> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    excludeSemantics: true,
    onTap: widget.onTap,
    child: ScaleTransition(
      scale: TweenSequence([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.07), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.07, end: 1.0), weight: 1),
      ]).animate(_c),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: widget.onTap == null
              ? null
              : () {
                  if (!MediaQuery.disableAnimationsOf(context)) _c.forward(from: 0);
                  widget.onTap!();
                },
          child: widget.child,
        ),
      ),
    ),
  );
}

/// صف نجوم موضوع: نجمة ممتلئة لكل نشاط أُنجز.
class KidsStars extends StatelessWidget {
  const KidsStars({super.key, required this.earned, required this.of, this.size = 20});
  final int earned;
  final int of;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < of; i++)
        Icon(
          i < earned ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: i < earned ? const Color(0xFFE8A200) : Theme.of(context).colorScheme.outline,
        ),
    ],
  );
}

IconData kidsActivityIcon(KidsActivity a) => switch (a) {
  KidsActivity.look => Icons.image_rounded,
  KidsActivity.listen => Icons.hearing_rounded,
  KidsActivity.read => Icons.menu_book_rounded,
  KidsActivity.spell => Icons.abc_rounded,
  KidsActivity.say => Icons.mic_rounded,
};
