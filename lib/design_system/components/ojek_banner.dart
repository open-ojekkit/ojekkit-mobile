import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/components/ojek_button.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

enum OjekBannerTone { info, warning, danger, live }

class OjekBanner extends StatelessWidget {
  const OjekBanner({
    super.key,
    required this.title,
    required this.message,
    this.tone = OjekBannerTone.info,
    this.icon,
  });

  final String title;
  final String message;
  final OjekBannerTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final (accent, defaultIcon) = switch (tone) {
      OjekBannerTone.info => (colors.primaryAction, Icons.info_outline_rounded),
      OjekBannerTone.warning => (colors.warning, Icons.warning_amber_rounded),
      OjekBannerTone.danger => (colors.danger, Icons.error_outline_rounded),
      OjekBannerTone.live => (colors.accentLive, Icons.check_circle_outline_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(OjekSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(OjekRadius.md),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 20, color: accent),
          const SizedBox(width: OjekSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: OjekTypography.subtitle.copyWith(color: colors.inkPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: OjekTypography.body.copyWith(color: colors.inkSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OjekEmptyState extends StatelessWidget {
  const OjekEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(OjekSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: colors.borderSubtle),
              ),
              child: Icon(icon, size: 26, color: colors.inkSecondary),
            ),
            const SizedBox(height: OjekSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: OjekTypography.title.copyWith(color: colors.inkPrimary),
            ),
            const SizedBox(height: OjekSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: OjekTypography.body.copyWith(color: colors.inkSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: OjekSpacing.md),
              OjekButton(
                label: actionLabel!,
                onPressed: onAction,
                size: OjekButtonSize.sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
