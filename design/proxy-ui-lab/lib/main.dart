import 'package:material_ui/material_ui.dart';

import 'mist/mist_app.dart';

void main() {
  runApp(const ProxyLabApp());
}

class ProxyLabApp extends StatelessWidget {
  const ProxyLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proxy UI Lab · Mist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF06070B),
      ),
      home: const MistApp(),
    );
  }
}
