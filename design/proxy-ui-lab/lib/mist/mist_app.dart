import 'package:material_ui/material_ui.dart';

import 'background.dart';
import 'components.dart';
import 'home_page.dart';
import 'proxies_page.dart';
import 'settings_page.dart';
import 'tools_page.dart';

/// The Mist mini-app: one quiet field shared by four screens.
class MistApp extends StatefulWidget {
  const MistApp({super.key});

  @override
  State<MistApp> createState() => _MistAppState();
}

class _MistAppState extends State<MistApp> with TickerProviderStateMixin {
  int _index = 0;

  late final AnimationController _drift =
      AnimationController(vsync: this, duration: const Duration(seconds: 26))..repeat();
  late final AnimationController _breath =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);

  @override
  void dispose() {
    _drift.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MistColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: MistBackground()),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    children: [
                      HomePage(drift: _drift, breath: _breath),
                      const ProxiesPage(),
                      const ToolsPage(),
                      const SettingsPage(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
                  child: MistDock(index: _index, onChanged: (i) => setState(() => _index = i)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
