import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.localeController,
    required this.isDark,
    required this.onToggleTheme,
  });

  final OjekLocaleController localeController;
  final bool isDark;
  final VoidCallback onToggleTheme;

  void _openLanguageSheet(BuildContext context) {
    final l10n = context.l10n;
    final currentCode = localeController.value.languageCode;

    showOjekBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final colors = OjekColors.of(ctx);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.languageLabel,
              style: OjekTypography.title.copyWith(color: colors.inkPrimary),
            ),
            const SizedBox(height: OjekSpacing.sm),
            OjekListTile(
              title: l10n.languageEnglish,
              trailing: currentCode == 'en'
                  ? Icon(Icons.check_rounded, color: colors.brandAccent)
                  : null,
              onTap: () {
                localeController.setLocale(const Locale('en'));
                Navigator.of(ctx).pop();
              },
            ),
            Divider(height: 1, color: colors.borderSubtle),
            OjekListTile(
              title: l10n.languageIndonesian,
              trailing: currentCode == 'id'
                  ? Icon(Icons.check_rounded, color: colors.brandAccent)
                  : null,
              onTap: () {
                localeController.setLocale(const Locale('id'));
                Navigator.of(ctx).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showPlaceholderNotice(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('$label — coming soon.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final l10n = context.l10n;
    final currentCode = localeController.value.languageCode;
    final currentLanguage =
        currentCode == 'id' ? l10n.languageIndonesian : l10n.languageEnglish;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          OjekSpacing.md,
          OjekSpacing.lg,
          OjekSpacing.md,
          OjekSpacing.xl,
        ),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colors.brandAccent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: colors.brandAccent,
                  ),
                ),
                const SizedBox(height: OjekSpacing.sm),
                Text(
                  'OjekKit Rider',
                  style: OjekTypography.title.copyWith(color: colors.inkPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  'rider@ojekkit.org',
                  style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: OjekSpacing.lg),
          _SectionLabel(l10n.sectionAccount),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.account_circle_outlined,
                title: l10n.manageProfile,
                onTap: () => _showPlaceholderNotice(context, l10n.manageProfile),
              ),
              _SettingsRow(
                icon: Icons.verified_user_outlined,
                title: l10n.securityPrivacy,
                onTap: () => _showPlaceholderNotice(context, l10n.securityPrivacy),
              ),
            ],
          ),
          const SizedBox(height: OjekSpacing.md),
          _SectionLabel(l10n.sectionPreferences),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationsLabel,
                onTap: () => _showPlaceholderNotice(context, l10n.notificationsLabel),
              ),
              _SettingsSwitchRow(
                icon: Icons.dark_mode_outlined,
                title: l10n.appearanceLabel,
                valueLabel: isDark ? l10n.themeDark : l10n.themeLight,
                value: isDark,
                onChanged: (_) => onToggleTheme(),
              ),
              _SettingsRow(
                icon: Icons.translate_rounded,
                title: l10n.languageLabel,
                valueText: currentLanguage,
                onTap: () => _openLanguageSheet(context),
              ),
            ],
          ),
          const SizedBox(height: OjekSpacing.md),
          _SectionLabel(l10n.sectionSupport),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.help_outline_rounded,
                title: l10n.helpCenter,
                onTap: () => _showPlaceholderNotice(context, l10n.helpCenter),
              ),
              _SettingsRow(
                icon: Icons.menu_book_outlined,
                title: l10n.termsPolicies,
                onTap: () => _showPlaceholderNotice(context, l10n.termsPolicies),
              ),
              _SettingsRow(
                icon: Icons.info_outline_rounded,
                title: l10n.aboutUs,
                onTap: () => _showPlaceholderNotice(
                  context,
                  'OjekKit · Map data © OpenStreetMap contributors',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: OjekSpacing.xxs, bottom: OjekSpacing.xs),
      child: Text(
        text,
        style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(OjekRadius.lg),
        border: Border.all(color: colors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 48, color: colors.borderSubtle),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.valueText,
  });

  final IconData icon;
  final String title;
  final String? valueText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: OjekSpacing.md, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.inkPrimary),
            const SizedBox(width: OjekSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: OjekTypography.body.copyWith(
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (valueText != null) ...[
              Text(
                valueText!,
                style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
              ),
              const SizedBox(width: OjekSpacing.xxs),
            ],
            Icon(Icons.chevron_right_rounded, size: 18, color: colors.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String valueLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: OjekSpacing.md, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.inkPrimary),
            const SizedBox(width: OjekSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: OjekTypography.body.copyWith(
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
            ),
            const SizedBox(width: OjekSpacing.xs),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: colors.brandAccentInk,
              activeTrackColor: colors.brandAccent,
            ),
          ],
        ),
      ),
    );
  }
}
