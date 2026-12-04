import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proxy_ui_lab/mist/mist_app.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(path));
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('SpaceGrotesk', 'assets/fonts/SpaceGrotesk.ttf');
    await _loadFont('Inter', 'assets/fonts/Inter.ttf');
    await _loadFont('JetBrainsMono', 'assets/fonts/JetBrainsMono.ttf');
  });

  final screens = <String, int>{
    'home': 0,
    'proxies': 1,
    'tools': 2,
    'settings': 3,
  };

  for (final entry in screens.entries) {
    testWidgets('mist golden ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const shotKey = Key('shot');
      await tester.pumpWidget(
        RepaintBoundary(
          key: shotKey,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: MistApp(),
          ),
        ),
      );
      await tester.pump();
      if (entry.value > 0) {
        await tester.tap(find.byKey(Key('dock-${entry.value}')));
      }
      // Mist runs continuous animations, so settle on a fixed frame.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await expectLater(
        find.byKey(shotKey),
        matchesGoldenFile('goldens/mist_${entry.key}.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('mist screens fit a compact phone', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: MistApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    for (var i = 1; i < 4; i++) {
      await tester.tap(find.byKey(Key('dock-$i')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'tab $i overflowed');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
