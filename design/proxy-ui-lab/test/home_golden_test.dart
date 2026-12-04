import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proxy_ui_lab/variants/variants.dart';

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

  final variants = <String, Widget>{
    'a_aurora': const MinimalHome(),
    'b_instrument': const InstrumentHome(),
    'c_paper': const PaperHome(),
    'd_glass': const GlassHome(),
    'e_mist': const MistHome(),
  };

  for (final entry in variants.entries) {
    testWidgets('golden ${entry.key}', (tester) async {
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
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF101014),
            ),
            home: entry.value,
          ),
        ),
      );
      // Mist runs a continuous animation, so settle on a fixed frame instead
      // of pumpAndSettle (which would never settle).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await expectLater(
        find.byKey(shotKey),
        matchesGoldenFile('goldens/${entry.key}.png'),
      );
      // Tear the tree down so the repeating tickers are disposed.
      await tester.pumpWidget(const SizedBox());
    });
  }
}
