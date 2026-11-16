import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekListTile extends StatelessWidget {
  const OjekListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OjekRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OjekSpacing.sm,
          vertical: OjekSpacing.sm,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: OjekSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: OjekTypography.subtitle.copyWith(color: colors.inkPrimary),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: OjekSpacing.sm),
              trailing!,
            ] else if (showChevron) ...[
              const SizedBox(width: OjekSpacing.sm),
              Icon(Icons.chevron_right_rounded, size: 20, color: colors.inkSecondary),
            ],
          ],
        ),
      ),
    );
  }
}
