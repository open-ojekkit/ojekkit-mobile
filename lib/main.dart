import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';
import 'package:ojekkit_mobile/l10n/app_localizations.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

void main() {
  runApp(const OjekKitApp());
}

class OjekKitApp extends StatefulWidget {
  const OjekKitApp({super.key});

  @override
  State<OjekKitApp> createState() => _OjekKitAppState();
}

class _OjekKitAppState extends State<OjekKitApp> {
  final _localeController = OjekLocaleController();
  bool _isDark = false;

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: _localeController,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'OjekKit',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: OjekTheme.light(),
          darkTheme: OjekTheme.dark(),
          themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
          home: HomePage(
            localeController: _localeController,
            isDark: _isDark,
            onToggleTheme: () => setState(() => _isDark = !_isDark),
          ),
        );
      },
    );
  }
}
