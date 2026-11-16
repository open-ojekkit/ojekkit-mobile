import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';

void main() {
  runApp(const OjekKitApp());
}

class OjekKitApp extends StatelessWidget {
  const OjekKitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OjekKit',
      debugShowCheckedModeBanner: false,
      theme: OjekTheme.light(),
      darkTheme: OjekTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const HomePage(),
    );
  }
}
