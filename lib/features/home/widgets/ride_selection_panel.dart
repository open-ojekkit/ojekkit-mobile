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
    final l10n = context.l10n;
    final motorbikeRaw = estimateFareIdr(distanceKm, RideVehicle.motorbike);
    final motorbikeFare = formatIdr(motorbikeRaw);
    final motorbikeOriginal = formatIdr(motorbikeRaw + 2000);
    final carFare = formatIdr(estimateFareIdr(distanceKm, RideVehicle.car));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VehicleSelectorRow(
          icon: Icons.two_wheeler_rounded,
          title: l10n.motorbike,
          seats: 1,
          etaText: 'Est. 2 mins away',
          fare: motorbikeFare,
          originalFare: motorbikeOriginal,
          selected: selectedVehicle == RideVehicle.motorbike,
          onTap: () => onSelectVehicle(RideVehicle.motorbike),
        ),
        _VehicleSelectorRow(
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
    );
  }
}

class _VehicleSelectorRow extends StatelessWidget {
  const _VehicleSelectorRow({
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
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected ? colors.brandAccent : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            13,
            12,
            OjekSpacing.md,
            12,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 38,
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? colors.brandAccent : colors.inkSecondary,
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
              const SizedBox(width: OjekSpacing.sm),
              _RadioIndicator(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.brandAccent : Colors.transparent,
        border: Border.all(
          color: selected ? colors.brandAccent : colors.borderSubtle,
          width: 1.5,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.brandAccentInk,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
