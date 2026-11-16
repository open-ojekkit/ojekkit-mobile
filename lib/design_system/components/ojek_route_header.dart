import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekRouteHeader extends StatelessWidget {
  const OjekRouteHeader({
    super.key,
    required this.originTitle,
    required this.originAddress,
    required this.destinationTitle,
    required this.destinationAddress,
    this.onTapOrigin,
    this.onTapDestination,
  });

  final String originTitle;
  final String originAddress;
  final String destinationTitle;
  final String destinationAddress;
  final VoidCallback? onTapOrigin;
  final VoidCallback? onTapDestination;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: OjekSpacing.sm),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.borderSubtle),
          bottom: BorderSide(color: colors.borderSubtle),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _EndpointColumn(
                icon: Icons.near_me_rounded,
                iconColor: colors.inkPrimary,
                label: originTitle,
                address: originAddress,
                onTap: onTapOrigin,
              ),
            ),
            VerticalDivider(
              width: OjekSpacing.lg,
              thickness: 1,
              color: colors.borderSubtle,
            ),
            Expanded(
              child: _EndpointColumn(
                icon: Icons.location_on_rounded,
                iconColor: colors.danger,
                label: destinationTitle,
                address: destinationAddress,
                onTap: onTapDestination,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EndpointColumn extends StatelessWidget {
  const _EndpointColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.address,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String address;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OjekRadius.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OjekTypography.caption.copyWith(
                    color: colors.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
          ),
        ],
      ),
    );
  }
}
