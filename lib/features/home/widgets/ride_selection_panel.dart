import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/models/ride_models.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

class RideSelectionPanel extends StatelessWidget {
  const RideSelectionPanel({
    super.key,
    required this.distanceKm,
    required this.selectedVehicle,
    required this.onSelectVehicle,
  });

  final double distanceKm;
  final RideVehicle selectedVehicle;
  final ValueChanged<RideVehicle> onSelectVehicle;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final l10n = context.l10n;
    final motorbikeRaw = estimateFareIdr(distanceKm, RideVehicle.motorbike);
    final motorbikeFare = formatIdr(motorbikeRaw);
    final motorbikeOriginal = formatIdr(motorbikeRaw + 2000);
    final carFare = formatIdr(estimateFareIdr(distanceKm, RideVehicle.car));

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(OjekRadius.sheet),
        ),
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: OjekSpacing.xs),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: colors.borderSubtle,
              borderRadius: BorderRadius.circular(OjekRadius.pill),
            ),
          ),
          const SizedBox(height: OjekSpacing.xs),
          _VehicleOptionRow(
            icon: Icons.two_wheeler_rounded,
            title: l10n.motorbike,
            seats: 1,
            etaText: 'Est. 2 mins away',
            fare: motorbikeFare,
            originalFare: motorbikeOriginal,
            selected: selectedVehicle == RideVehicle.motorbike,
            onTap: () => onSelectVehicle(RideVehicle.motorbike),
          ),
          _VehicleOptionRow(
            icon: Icons.directions_car_rounded,
            title: l10n.car,
            seats: 4,
            etaText: 'Est. 4 mins away',
            fare: carFare,
            selected: selectedVehicle == RideVehicle.car,
            onTap: () => onSelectVehicle(RideVehicle.car),
          ),
          const SizedBox(height: OjekSpacing.xs),
        ],
      ),
    );
  }
}

class _VehicleOptionRow extends StatelessWidget {
  const _VehicleOptionRow({
    required this.icon,
    required this.title,
    required this.seats,
    required this.etaText,
    required this.fare,
    required this.selected,
    required this.onTap,
    this.originalFare,
  });

  final IconData icon;
  final String title;
  final int seats;
  final String etaText;
  final String fare;
  final String? originalFare;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Material(
      color: selected ? colors.surfaceElevated : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OjekSpacing.md,
            vertical: 14,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Icon(
                  icon,
                  size: 30,
                  color: selected ? colors.accentLive : colors.inkSecondary,
                ),
              ),
              const SizedBox(width: OjekSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: OjekTypography.subtitle.copyWith(color: colors.inkPrimary),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.person, size: 13, color: colors.inkSecondary),
                        const SizedBox(width: 2),
                        Text(
                          '$seats',
                          style: OjekTypography.caption.copyWith(
                            color: colors.inkSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      etaText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OjekSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fare,
                    style: OjekTypography.telemetry.copyWith(
                      color: colors.inkPrimary,
                      fontSize: 15,
                    ),
                  ),
                  if (originalFare != null)
                    Text(
                      originalFare!,
                      style: OjekTypography.caption.copyWith(
                        color: colors.inkMuted,
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
