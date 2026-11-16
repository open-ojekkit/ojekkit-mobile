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
      padding: const EdgeInsets.fromLTRB(
        OjekSpacing.md,
        OjekSpacing.sm,
        OjekSpacing.md,
        OjekSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.bgCanvas,
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _VehicleChoiceTile(
              icon: Icons.two_wheeler_rounded,
              title: l10n.motorbike,
              meta: l10n.motorbikeMeta,
              fare: motorbikeFare,
              selected: selectedVehicle == RideVehicle.motorbike,
              onTap: () => onSelectVehicle(RideVehicle.motorbike),
            ),
          ),
          const SizedBox(width: OjekSpacing.sm),
          Expanded(
            child: _VehicleChoiceTile(
              icon: Icons.directions_car_rounded,
              title: l10n.car,
              meta: l10n.carMeta,
              fare: carFare,
              selected: selectedVehicle == RideVehicle.car,
              onTap: () => onSelectVehicle(RideVehicle.car),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleChoiceTile extends StatelessWidget {
  const _VehicleChoiceTile({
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
      color: selected ? colors.surfaceElevated : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OjekRadius.md),
        side: BorderSide(
          color: selected ? colors.primaryAction : colors.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(OjekSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 20, color: colors.inkPrimary),
                  Text(
                    fare,
                    style: OjekTypography.telemetry.copyWith(
                      color: colors.accentLive,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OjekSpacing.xs),
              Text(
                title,
                style: OjekTypography.subtitle.copyWith(color: colors.inkPrimary),
              ),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
