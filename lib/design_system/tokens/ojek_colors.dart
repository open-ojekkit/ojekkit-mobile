import 'package:material_ui/material_ui.dart';

@immutable
class OjekColors extends ThemeExtension<OjekColors> {
  const OjekColors({
    required this.bgCanvas,
    required this.surface,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.primaryAction,
    required this.primaryActionInk,
    required this.accentSignal,
    required this.accentSignalInk,
    required this.accentLive,
    required this.danger,
    required this.warning,
    required this.headerGlow,
    required this.brandAccent,
    required this.brandAccentInk,
  });

  final Color bgCanvas;
  final Color surface;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color primaryAction;
  final Color primaryActionInk;
  final Color accentSignal;
  final Color accentSignalInk;
  final Color accentLive;
  final Color danger;
  final Color warning;
  final Color headerGlow;
  final Color brandAccent;
  final Color brandAccentInk;

  static const dark = OjekColors(
    bgCanvas: Color(0xFF05070B),
    surface: Color(0xFF0E121A),
    surfaceElevated: Color(0xFF161C28),
    borderSubtle: Color(0xFF1F2634),
    inkPrimary: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFF94A3B8),
    inkMuted: Color(0xFF5C667A),
    primaryAction: Color(0xFFB4C8DE),
    primaryActionInk: Color(0xFF06080D),
    accentSignal: Color(0xFFF5C400),
    accentSignalInk: Color(0xFF090B10),
    accentLive: Color(0xFF22C55E),
    danger: Color(0xFFEF4444),
    warning: Color(0xFFF59E0B),
    headerGlow: Color(0xFF13213D),
    brandAccent: Color(0xFFFF6B00),
    brandAccentInk: Color(0xFFFFFFFF),
  );

  static const light = OjekColors(
    bgCanvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF4F5F7),
    borderSubtle: Color(0xFFE5E7EB),
    inkPrimary: Color(0xFF0B0F17),
    inkSecondary: Color(0xFF525866),
    inkMuted: Color(0xFF9CA3AF),
    primaryAction: Color(0xFF0B0F17),
    primaryActionInk: Color(0xFFFFFFFF),
    accentSignal: Color(0xFFF5C400),
    accentSignalInk: Color(0xFF0B0F17),
    accentLive: Color(0xFF16A34A),
    danger: Color(0xFFDC2626),
    warning: Color(0xFFD97706),
    headerGlow: Color(0xFFF1F5F9),
    brandAccent: Color(0xFFFF6B00),
    brandAccentInk: Color(0xFFFFFFFF),
  );

  static OjekColors of(BuildContext context) {
    return Theme.of(context).extension<OjekColors>() ?? dark;
  }

  @override
  OjekColors copyWith({
    Color? bgCanvas,
    Color? surface,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? primaryAction,
    Color? primaryActionInk,
    Color? accentSignal,
    Color? accentSignalInk,
    Color? accentLive,
    Color? danger,
    Color? warning,
    Color? headerGlow,
    Color? brandAccent,
    Color? brandAccentInk,
  }) {
    return OjekColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      primaryAction: primaryAction ?? this.primaryAction,
      primaryActionInk: primaryActionInk ?? this.primaryActionInk,
      accentSignal: accentSignal ?? this.accentSignal,
      accentSignalInk: accentSignalInk ?? this.accentSignalInk,
      accentLive: accentLive ?? this.accentLive,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      headerGlow: headerGlow ?? this.headerGlow,
      brandAccent: brandAccent ?? this.brandAccent,
      brandAccentInk: brandAccentInk ?? this.brandAccentInk,
    );
  }

  @override
  OjekColors lerp(ThemeExtension<OjekColors>? other, double t) {
    if (other is! OjekColors) return this;
    return OjekColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      primaryActionInk: Color.lerp(primaryActionInk, other.primaryActionInk, t)!,
      accentSignal: Color.lerp(accentSignal, other.accentSignal, t)!,
      accentSignalInk: Color.lerp(accentSignalInk, other.accentSignalInk, t)!,
      accentLive: Color.lerp(accentLive, other.accentLive, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      headerGlow: Color.lerp(headerGlow, other.headerGlow, t)!,
      brandAccent: Color.lerp(brandAccent, other.brandAccent, t)!,
      brandAccentInk: Color.lerp(brandAccentInk, other.brandAccentInk, t)!,
    );
  }
}
