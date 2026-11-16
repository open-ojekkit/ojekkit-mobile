import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';

abstract final class OjekTheme {
  static ThemeData dark() => _build(Brightness.dark, OjekColors.dark);

  static ThemeData light() => _build(Brightness.light, OjekColors.light);

  static ThemeData _build(Brightness brightness, OjekColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primaryAction,
      onPrimary: colors.primaryActionInk,
      secondary: colors.accentSignal,
      onSecondary: colors.accentSignalInk,
      error: colors.danger,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.inkPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bgCanvas,
      dividerColor: colors.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bgCanvas,
        foregroundColor: colors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      extensions: [colors],
    );
  }
}
