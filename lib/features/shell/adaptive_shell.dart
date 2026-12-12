import 'package:material_ui/material_ui.dart';

import '../../core/ui/strings.dart';
import '../../core/ui/theme.dart';
import '../home/home_screen.dart';
import '../memory/review_screen.dart';
import '../more/more_screen.dart';
import 'placeholder_screen.dart';

/// هيكل التنقل نفسه على الجهازين، والذي يتغير هو مكانه فقط:
/// شريط سفلي على الهاتف، وشريط جانبي ثابت (على اليمين) في الشاشات العريضة.
class AdaptiveShell extends StatefulWidget {
  const AdaptiveShell({super.key});

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  int _index = 0;

  static const _items = [
    (icon: Icons.today_outlined, selected: Icons.today, label: S.navToday),
    (icon: Icons.style_outlined, selected: Icons.style, label: S.navReview),
    (icon: Icons.insights_outlined, selected: Icons.insights, label: S.navProgress),
    (icon: Icons.more_horiz, selected: Icons.more_horiz, label: S.navMore),
  ];

  Widget _page(int i) => switch (i) {
        0 => const HomeScreen(),
        1 => const ReviewScreen(),
        2 => const PlaceholderScreen(title: S.navProgress, message: S.progressPlaceholder),
        _ => const MoreScreen(),
      };

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final page = _page(_index);
      if (constraints.maxWidth >= wideLayoutMinWidth) {
        return Scaffold(
          body: Row(children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final it in _items)
                  NavigationRailDestination(
                    icon: Icon(it.icon),
                    selectedIcon: Icon(it.selected),
                    label: Text(it.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ]),
        );
      }
      return Scaffold(
        body: page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: [
            for (final it in _items)
              NavigationDestination(
                icon: Icon(it.icon),
                selectedIcon: Icon(it.selected),
                label: it.label,
              ),
          ],
        ),
      );
    });
  }
}
