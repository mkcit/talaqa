import 'package:material_ui/material_ui.dart';

import '../../core/ui/strings.dart';
import '../system_check/system_check_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text(S.navMore)),
        body: ListView(children: [
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: const Text(S.systemCheck),
            subtitle: const Text(S.systemCheckSubtitle),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SystemCheckScreen()),
            ),
          ),
        ]),
      );
}
