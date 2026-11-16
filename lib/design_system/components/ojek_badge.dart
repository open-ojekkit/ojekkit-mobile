import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekTelemetryChip extends StatelessWidget {
  const OjekTelemetryChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final valueColor = accentColor ?? colors.accentLive;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(OjekRadius.sm),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.inkPrimary),
          const SizedBox(width: OjekSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: OjekTypography.caption.copyWith(
                  color: colors.inkSecondary,
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: OjekTypography.telemetry.copyWith(
                  color: valueColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OjekProgressRing extends StatelessWidget {
  const OjekProgressRing({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 2.8,
            backgroundColor: colors.borderSubtle,
            valueColor: AlwaysStoppedAnimation<Color>(colors.primaryAction),
          ),
        ),
        const SizedBox(width: OjekSpacing.sm),
        Text(
          '$current / $total $label',
          style: OjekTypography.subtitle.copyWith(
            color: colors.inkPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
