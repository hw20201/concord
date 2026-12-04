import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_ui_lab/main.dart';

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

  testWidgets('mist app builds and switches tabs', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const ProxyLabApp());
    await tester.pump();

    expect(find.text('CONNECTED'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dock-3')));
    await tester.pump();

    expect(find.text('TUN mode'), findsOneWidget);

    // Dispose the tree so any repeating tickers are torn down.
    await tester.pumpWidget(const SizedBox());
  });
}
