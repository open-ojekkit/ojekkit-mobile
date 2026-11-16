import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';

class RoutePromptPanel extends StatelessWidget {
  const RoutePromptPanel({
    super.key,
    required this.pickupHint,
    required this.destinationHint,
    required this.onUseCurrentLocation,
    required this.onTapDestination,
    this.pickupAddress,
    this.onTapPickup,
  });

  final String? pickupAddress;
  final String pickupHint;
  final String destinationHint;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onTapDestination;
  final VoidCallback? onTapPickup;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final hasPickup = pickupAddress != null && pickupAddress!.isNotEmpty;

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
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OjekSpacing.md,
              OjekSpacing.sm,
              OjekSpacing.xs,
              OjekSpacing.md,
            ),
            child: Column(
              children: [
                _RouteRow(
                  leading: _PickupDot(color: colors.accentLive),
                  text: hasPickup ? pickupAddress! : pickupHint,
                  isPlaceholder: !hasPickup,
                  onTap: onTapPickup ?? onUseCurrentLocation,
                  trailing: IconButton(
                    icon: Icon(
                      Icons.my_location_rounded,
                      size: 20,
                      color: hasPickup ? colors.accentLive : colors.primaryAction,
                    ),
                    tooltip: 'Use current GPS',
                    onPressed: onUseCurrentLocation,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      children: [
                        _DotConnector(color: colors.inkMuted),
                        const SizedBox(height: 3),
                        _DotConnector(color: colors.inkMuted),
                      ],
                    ),
                  ),
                ),
                _RouteRow(
                  leading: Icon(
                    Icons.location_on_rounded,
                    size: 22,
                    color: colors.danger,
                  ),
                  text: destinationHint,
                  isPlaceholder: true,
                  onTap: onTapDestination,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.leading,
    required this.text,
    required this.isPlaceholder,
    this.trailing,
    this.onTap,
  });

  final Widget leading;
  final String text;
  final bool isPlaceholder;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OjekRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 22, child: Center(child: leading)),
            const SizedBox(width: OjekSpacing.sm),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OjekTypography.subtitle.copyWith(
                  color: isPlaceholder ? colors.inkMuted : colors.inkPrimary,
                  fontWeight: isPlaceholder ? FontWeight.w500 : FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _PickupDot extends StatelessWidget {
  const _PickupDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _DotConnector extends StatelessWidget {
  const _DotConnector({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2,
      height: 3,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
