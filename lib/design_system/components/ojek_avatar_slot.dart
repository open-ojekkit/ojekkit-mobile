import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekAvatarSlot extends StatelessWidget {
  const OjekAvatarSlot({
    super.key,
    required this.label,
    this.initials,
    this.icon = Icons.add_rounded,
    this.isEmpty = false,
    this.isOnline = false,
    this.onTap,
  });

  final String label;
  final String? initials;
  final IconData icon;
  final bool isEmpty;
  final bool isOnline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OjekRadius.md),
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isEmpty ? Colors.transparent : colors.surfaceElevated,
                    border: Border.all(
                      color: isOnline ? colors.accentLive : colors.borderSubtle,
                      width: isOnline ? 2 : 1.5,
                    ),
                  ),
                  child: Center(
                    child: isEmpty
                        ? Icon(icon, size: 22, color: colors.inkSecondary)
                        : Text(
                            initials ?? 'OK',
                            style: OjekTypography.subtitle.copyWith(color: colors.inkPrimary),
                          ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors.accentLive,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.bgCanvas, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
