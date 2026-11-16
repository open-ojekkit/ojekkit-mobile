import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

enum OjekButtonVariant { primary, secondary, signal, outline, ghost, destructive }

enum OjekButtonSize { sm, md, lg }

class OjekButton extends StatelessWidget {
  const OjekButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = OjekButtonVariant.primary,
    this.size = OjekButtonSize.md,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final OjekButtonVariant variant;
  final OjekButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final enabled = onPressed != null && !isLoading;
    final palette = _resolvePalette(colors);
    final metrics = _resolveMetrics();

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: metrics.iconSize,
            height: metrics.iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(palette.fg),
            ),
          ),
          const SizedBox(width: OjekSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: metrics.iconSize, color: palette.fg),
          const SizedBox(width: OjekSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: OjekTypography.subtitle.copyWith(
              fontSize: metrics.fontSize,
              color: palette.fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: palette.bg,
        shape: StadiumBorder(
          side: palette.border != null
              ? BorderSide(color: palette.border!, width: 1)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: metrics.minHeight),
            child: Padding(
              padding: metrics.padding,
              child: Center(widthFactor: expanded ? null : 1, child: content),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonPalette _resolvePalette(OjekColors colors) {
    return switch (variant) {
      OjekButtonVariant.primary => _ButtonPalette(
          bg: colors.primaryAction,
          fg: colors.primaryActionInk,
        ),
      OjekButtonVariant.secondary => _ButtonPalette(
          bg: colors.surfaceElevated,
          fg: colors.inkPrimary,
          border: colors.borderSubtle,
        ),
      OjekButtonVariant.signal => _ButtonPalette(
          bg: colors.accentSignal,
          fg: colors.accentSignalInk,
        ),
      OjekButtonVariant.outline => _ButtonPalette(
          bg: Colors.transparent,
          fg: colors.inkPrimary,
          border: colors.borderSubtle,
        ),
      OjekButtonVariant.ghost => _ButtonPalette(
          bg: Colors.transparent,
          fg: colors.inkSecondary,
        ),
      OjekButtonVariant.destructive => _ButtonPalette(
          bg: colors.danger,
          fg: Colors.white,
        ),
    };
  }

  _ButtonMetrics _resolveMetrics() {
    return switch (size) {
      OjekButtonSize.sm => const _ButtonMetrics(
          minHeight: 36,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          fontSize: 13,
          iconSize: 16,
        ),
      OjekButtonSize.md => const _ButtonMetrics(
          minHeight: 46,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          fontSize: 14,
          iconSize: 18,
        ),
      OjekButtonSize.lg => const _ButtonMetrics(
          minHeight: 54,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          fontSize: 15,
          iconSize: 20,
        ),
    };
  }
}

class OjekIconButton extends StatelessWidget {
  const OjekIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.circular = true,
    this.inverted = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool circular;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final bg = inverted
        ? colors.inkPrimary
        : (circular ? colors.surface : colors.inkPrimary);
    final fg = inverted
        ? colors.bgCanvas
        : (circular ? colors.inkPrimary : colors.bgCanvas);
    final shape = circular
        ? CircleBorder(side: BorderSide(color: colors.borderSubtle))
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          );

    final button = Material(
      color: bg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: fg),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class _ButtonPalette {
  const _ButtonPalette({required this.bg, required this.fg, this.border});

  final Color bg;
  final Color fg;
  final Color? border;
}

class _ButtonMetrics {
  const _ButtonMetrics({
    required this.minHeight,
    required this.padding,
    required this.fontSize,
    required this.iconSize,
  });

  final double minHeight;
  final EdgeInsets padding;
  final double fontSize;
  final double iconSize;
}
