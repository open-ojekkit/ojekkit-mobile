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
    final motorbikeFare = formatIdr(estimateFareIdr(distanceKm, RideVehicle.motorbike));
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
            meta: l10n.motorbikeMeta,
            fare: motorbikeFare,
            selected: selectedVehicle == RideVehicle.motorbike,
            onTap: () => onSelectVehicle(RideVehicle.motorbike),
          ),
          Divider(height: 1, indent: 72, color: colors.borderSubtle),
          _VehicleOptionRow(
            icon: Icons.directions_car_rounded,
            title: l10n.car,
            meta: l10n.carMeta,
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
    required this.meta,
    required this.fare,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String meta;
  final String fare;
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? colors.primaryAction : colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(OjekRadius.md),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: selected ? colors.primaryActionInk : colors.inkPrimary,
                ),
              ),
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
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OjekSpacing.sm),
              Text(
                fare,
                style: OjekTypography.telemetry.copyWith(
                  color: colors.inkPrimary,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: OjekSpacing.xxs),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
