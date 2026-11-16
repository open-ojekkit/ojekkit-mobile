import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekTextField extends StatelessWidget {
  const OjekTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: OjekTypography.caption.copyWith(
              color: colors.inkPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: OjekSpacing.xs),
        ],
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          enabled: enabled,
          style: OjekTypography.body.copyWith(color: colors.inkPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: OjekTypography.body.copyWith(color: colors.inkMuted),
            filled: true,
            fillColor: colors.surfaceElevated,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: OjekSpacing.md,
              vertical: 14,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 18, color: colors.inkSecondary)
                : null,
            suffixIcon: suffixIcon != null
                ? IconButton(
                    icon: Icon(suffixIcon, size: 18, color: colors.inkSecondary),
                    onPressed: onSuffixTap,
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OjekRadius.md),
              borderSide: BorderSide(
                color: hasError ? colors.danger : Colors.transparent,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OjekRadius.md),
              borderSide: BorderSide(
                color: hasError ? colors.danger : colors.primaryAction,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OjekRadius.md),
              borderSide: BorderSide(color: colors.borderSubtle),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: OjekSpacing.xxs),
          Text(
            errorText!,
            style: OjekTypography.caption.copyWith(color: colors.danger),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: OjekSpacing.xxs),
          Text(
            helperText!,
            style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
          ),
        ],
      ],
    );
  }
}

class OjekSearchField extends StatelessWidget {
  const OjekSearchField({
    super.key,
    this.controller,
    this.hint = 'Search destination or address',
    this.onChanged,
    this.onClear,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: OjekTypography.body.copyWith(color: colors.inkPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: OjekTypography.body.copyWith(color: colors.inkMuted),
        filled: true,
        fillColor: colors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: OjekSpacing.md,
          vertical: 12,
        ),
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: colors.inkSecondary),
        suffixIcon: onClear != null
            ? IconButton(
                icon: Icon(Icons.close_rounded, size: 18, color: colors.inkSecondary),
                onPressed: onClear,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OjekRadius.pill),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OjekRadius.pill),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OjekRadius.pill),
          borderSide: BorderSide(color: colors.primaryAction, width: 1.5),
        ),
      ),
    );
  }
}
