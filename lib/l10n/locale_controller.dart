import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/l10n/app_localizations.dart';

class OjekLocaleController extends ValueNotifier<Locale> {
  OjekLocaleController([super.initial = const Locale('en')]);

  static const supported = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  void setLocale(Locale locale) {
    if (value != locale) {
      value = locale;
    }
  }
}

extension OjekL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
