import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';

class ShowcasePage extends StatefulWidget {
  const ShowcasePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  final _searchController = TextEditingController();
  final _phoneController = TextEditingController(text: '+62 812-3456-7890');
  bool _shareLiveLocation = true;
  bool _acceptCash = true;
  int _selectedChip = 0;
  int _selectedTab = 0;
  bool _loadingButton = false;

  @override
  void dispose() {
    _searchController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _triggerLoading() {
    setState(() => _loadingButton = true);
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _loadingButton = false);
    });
  }

  void _openPreviewSheet(BuildContext context) {
    showOjekBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GoRide Match',
            style: OjekTypography.title.copyWith(color: OjekColors.of(ctx).inkPrimary),
          ),
          const SizedBox(height: OjekSpacing.xxs),
          Text(
            'Budi Santoso · Honda Vario 160 · B 4210 KTS',
            style: OjekTypography.caption.copyWith(color: OjekColors.of(ctx).inkSecondary),
          ),
          const SizedBox(height: OjekSpacing.md),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OjekSpecTile(icon: Icons.two_wheeler_rounded, value: '2 min'),
              OjekSpecTile(icon: Icons.route_rounded, value: '3.4 km'),
              OjekSpecTile(icon: Icons.payments_outlined, value: 'Rp13.500'),
            ],
          ),
          const SizedBox(height: OjekSpacing.md),
          OjekButton(
            label: 'Confirm Pickup',
            expanded: true,
            size: OjekButtonSize.lg,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, -0.35),
            colors: [colors.headerGlow, colors.bgCanvas],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OjekSpacing.md,
              OjekSpacing.sm,
              OjekSpacing.md,
              OjekSpacing.xl,
            ),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const OjekProgressRing(current: 2, total: 3, label: 'Completed'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OjekButton(
                        label: 'Skip',
                        variant: OjekButtonVariant.secondary,
                        size: OjekButtonSize.sm,
                        onPressed: () {},
                      ),
                      const SizedBox(width: OjekSpacing.xs),
                      OjekIconButton(
                        icon: widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        tooltip: widget.isDark ? 'Light mode' : 'Dark mode',
                        onPressed: widget.onToggleTheme,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: OjekSpacing.lg),
              Text(
                'OjekKit Components',
                style: OjekTypography.display.copyWith(color: colors.inkPrimary),
              ),
              const SizedBox(height: OjekSpacing.xxs),
              Text(
                'Pre-defined UI primitives shared across Passenger and Driver modes.',
                style: OjekTypography.body.copyWith(color: colors.inkSecondary),
              ),

              const SizedBox(height: OjekSpacing.lg),
              _SectionTitle('Active Trip & Telemetry'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OjekButton(
                    label: 'Ride with me',
                    variant: OjekButtonVariant.signal,
                    size: OjekButtonSize.sm,
                    onPressed: () {},
                  ),
                  Text(
                    '01:38',
                    style: OjekTypography.telemetry.copyWith(
                      color: colors.inkPrimary,
                      fontSize: 16,
                    ),
                  ),
                  OjekButton(
                    label: 'End',
                    variant: OjekButtonVariant.outline,
                    size: OjekButtonSize.sm,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: OjekSpacing.sm),
              const OjekRouteHeader(
                originTitle: 'Current Location',
                originAddress: 'No. 1 Jl. Boulevard Barat Raya',
                destinationTitle: 'Destination',
                destinationAddress: 'Mall Kelapa Gading',
              ),
              const SizedBox(height: OjekSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      OjekTelemetryChip(
                        icon: Icons.access_time_filled_rounded,
                        label: 'ETA',
                        value: '3:25 PM',
                      ),
                      SizedBox(width: OjekSpacing.xs),
                      OjekTelemetryChip(
                        icon: Icons.speed_rounded,
                        label: 'Speed',
                        value: '42.0 km/h',
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      OjekIconButton(icon: Icons.menu_rounded, circular: false, onPressed: () {}),
                      const SizedBox(width: OjekSpacing.xs),
                      OjekIconButton(icon: Icons.near_me_rounded, inverted: true, onPressed: () {}),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: OjekSpacing.xl),
              _SectionTitle('Contacts & Driver Slots'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OjekAvatarSlot(label: 'Budi S.', initials: 'BS', isOnline: true, onTap: () {}),
                  OjekAvatarSlot(label: 'e.g. Mom', isEmpty: true, onTap: () {}),
                  OjekAvatarSlot(label: 'e.g. Dad', isEmpty: true, onTap: () {}),
                  OjekAvatarSlot(label: 'Emergency', isEmpty: true, icon: Icons.shield_outlined, onTap: () {}),
                ],
              ),
              const SizedBox(height: OjekSpacing.md),
              OjekSearchField(
                controller: _searchController,
                onClear: () => setState(() => _searchController.clear()),
              ),
              const SizedBox(height: OjekSpacing.xs),
              OjekListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.surfaceElevated,
                  child: Icon(Icons.link_rounded, color: colors.inkPrimary, size: 18),
                ),
                title: 'Invite Via Link',
                subtitle: 'Share live trip link with trusted contacts',
                showChevron: true,
                onTap: () {},
              ),
              Divider(height: 1, color: colors.borderSubtle),
              OjekListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.surfaceElevated,
                  child: Text('AS', style: OjekTypography.caption.copyWith(color: colors.inkPrimary)),
                ),
                title: 'Alex Smith',
                subtitle: 'From Contacts',
                trailing: OjekButton(
                  label: '+ Invite',
                  size: OjekButtonSize.sm,
                  onPressed: () {},
                ),
              ),
              Divider(height: 1, color: colors.borderSubtle),

              const SizedBox(height: OjekSpacing.xl),
              _SectionTitle('Tabs, Spec Tiles & Sheet'),
              OjekTabBar(
                tabs: const ['Info', 'Tariffs', 'Support'],
                selectedIndex: _selectedTab,
                onChanged: (i) => setState(() => _selectedTab = i),
              ),
              const SizedBox(height: OjekSpacing.md),
              const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    OjekSpecTile(icon: Icons.battery_charging_full_rounded, value: '174 km'),
                    SizedBox(width: OjekSpacing.xs),
                    OjekSpecTile(icon: Icons.two_wheeler_rounded, value: '2 helmets'),
                    SizedBox(width: OjekSpacing.xs),
                    OjekSpecTile(icon: Icons.credit_card_rounded, value: 'QRIS / Cash'),
                    SizedBox(width: OjekSpacing.xs),
                    OjekSpecTile(icon: Icons.star_rounded, value: '4.95'),
                  ],
                ),
              ),
              const SizedBox(height: OjekSpacing.sm),
              OjekSwitch(
                label: 'Share live trip location',
                subtitle: 'Visible to emergency contacts while on trip',
                value: _shareLiveLocation,
                onChanged: (v) => setState(() => _shareLiveLocation = v),
              ),
              Divider(height: 1, color: colors.borderSubtle),
              OjekListTile(
                title: 'Report issue',
                showChevron: true,
                onTap: () => _openPreviewSheet(context),
              ),
              const SizedBox(height: OjekSpacing.sm),
              OjekButton(
                label: 'Open Bottom Sheet',
                variant: OjekButtonVariant.secondary,
                expanded: true,
                onPressed: () => _openPreviewSheet(context),
              ),

              const SizedBox(height: OjekSpacing.xl),
              _SectionTitle('Forms, Buttons & Feedback'),
              OjekTextField(
                label: 'Phone Number',
                controller: _phoneController,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                helperText: 'Used for driver arrival calls & OTP.',
              ),
              const SizedBox(height: OjekSpacing.md),
              const OjekTextField(
                label: 'Promo Code',
                hint: 'Enter voucher code',
                prefixIcon: Icons.confirmation_number_outlined,
                errorText: 'Voucher expired or not valid for GoRide.',
              ),
              const SizedBox(height: OjekSpacing.sm),
              OjekCheckbox(
                label: 'Accept cash payments',
                value: _acceptCash,
                onChanged: (v) => setState(() => _acceptCash = v),
              ),
              const SizedBox(height: OjekSpacing.xs),
              Wrap(
                spacing: OjekSpacing.xs,
                children: [
                  OjekChip(
                    label: 'GoRide',
                    icon: Icons.two_wheeler_rounded,
                    selected: _selectedChip == 0,
                    onTap: () => setState(() => _selectedChip = 0),
                  ),
                  OjekChip(
                    label: 'GoRide Comfort',
                    icon: Icons.bolt_rounded,
                    selected: _selectedChip == 1,
                    onTap: () => setState(() => _selectedChip = 1),
                  ),
                ],
              ),
              const SizedBox(height: OjekSpacing.md),
              Wrap(
                spacing: OjekSpacing.xs,
                runSpacing: OjekSpacing.xs,
                children: [
                  OjekButton(
                    label: _loadingButton ? 'Matching...' : 'Loading',
                    isLoading: _loadingButton,
                    onPressed: _triggerLoading,
                  ),
                  const OjekButton(label: 'Disabled', onPressed: null),
                  OjekButton(
                    label: 'Destructive',
                    variant: OjekButtonVariant.destructive,
                    onPressed: () {},
                  ),
                  OjekButton(
                    label: 'Ghost',
                    variant: OjekButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: OjekSpacing.md),
              const OjekBanner(
                title: 'GPS Signal Weak',
                message: 'Move outdoors or enable high-accuracy location for faster pickup.',
                tone: OjekBannerTone.warning,
              ),
              const SizedBox(height: OjekSpacing.md),
              OjekEmptyState(
                icon: Icons.two_wheeler_rounded,
                title: 'No Drivers Nearby',
                description: 'All nearby riders are currently on a trip. Try again in a moment.',
                actionLabel: 'Retry Search',
                onAction: () {},
              ),
              const SizedBox(height: OjekSpacing.lg),
              OjekButton(
                label: 'Finish',
                expanded: true,
                size: OjekButtonSize.lg,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: OjekSpacing.sm),
      child: Text(
        title,
        style: OjekTypography.title.copyWith(color: colors.inkPrimary),
      ),
    );
  }
}
