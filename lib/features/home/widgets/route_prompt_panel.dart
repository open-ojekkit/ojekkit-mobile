import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';

/// Read-only route summary displayed inside the bottom sheet.
class RoutePromptPanel extends StatelessWidget {
  const RoutePromptPanel({
    super.key,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.emptyText,
    this.pickupAddress,
    this.destinationAddress,
  });

  final String pickupLabel;
  final String destinationLabel;
  final String emptyText;
  final String? pickupAddress;
  final String? destinationAddress;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final hasPickup = pickupAddress != null && pickupAddress!.isNotEmpty;
    final hasDestination = destinationAddress != null && destinationAddress!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OjekSpacing.md,
        OjekSpacing.xs,
        OjekSpacing.md,
        OjekSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReadOnlyRouteRow(
            leading: _PickupDot(color: colors.accentLive),
            label: pickupLabel,
            value: hasPickup ? pickupAddress! : emptyText,
            isEmpty: !hasPickup,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Column(
              children: [
                _DotConnector(color: colors.inkMuted),
                const SizedBox(height: 3),
                _DotConnector(color: colors.inkMuted),
              ],
            ),
          ),
          _ReadOnlyRouteRow(
            leading: Icon(
              Icons.location_on_rounded,
              size: 20,
              color: colors.danger,
            ),
            label: destinationLabel,
            value: hasDestination ? destinationAddress! : emptyText,
            isEmpty: !hasDestination,
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyRouteRow extends StatelessWidget {
  const _ReadOnlyRouteRow({
    required this.leading,
    required this.label,
    required this.value,
    required this.isEmpty,
  });

  final Widget leading;
  final String label;
  final String value;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 22, child: Center(child: leading)),
          const SizedBox(width: OjekSpacing.sm),
          Text(
            '$label: ',
            style: OjekTypography.caption.copyWith(color: colors.inkMuted),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OjekTypography.body.copyWith(
                color: isEmpty ? colors.inkMuted : colors.inkPrimary,
                fontWeight: isEmpty ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
        ],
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
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 5,
          height: 5,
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
