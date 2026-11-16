import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

enum RideVehicle { motorbike, car }

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.localeController});

  final OjekLocaleController localeController;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  RideVehicle _vehicle = RideVehicle.motorbike;
  String _destination = 'Mall Kelapa Gading';
  String _query = '';
  int _navIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _estimateFareIdr(double distanceKm, RideVehicle vehicle) {
    final base = vehicle == RideVehicle.motorbike ? 5000 : 12000;
    final perKm = vehicle == RideVehicle.motorbike ? 2500 : 4800;
    return ((base + distanceKm * perKm) / 500).round() * 500;
  }

  String _formatIdr(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp$buffer';
  }

  void _selectAndConfirm(RideVehicle vehicle) {
    setState(() => _vehicle = vehicle);
    final l10n = context.l10n;
    const distanceKm = 3.4;
    final fare = _formatIdr(_estimateFareIdr(distanceKm, vehicle));
    final vehicleLabel = vehicle == RideVehicle.motorbike ? l10n.motorbike : l10n.car;
    final eta = vehicle == RideVehicle.motorbike ? '2 min' : '4 min';

    showOjekBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final colors = OjekColors.of(ctx);
        final sheetL10n = ctx.l10n;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sheetL10n.confirmVehicle(vehicleLabel),
              style: OjekTypography.title.copyWith(color: colors.inkPrimary),
            ),
            const SizedBox(height: OjekSpacing.sm),
            OjekRouteHeader(
              originTitle: sheetL10n.pickup,
              originAddress: 'Jl. Boulevard Barat Raya',
              destinationTitle: sheetL10n.destination,
              destinationAddress: _destination,
            ),
            const SizedBox(height: OjekSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OjekSpecTile(
                  icon: vehicle == RideVehicle.motorbike
                      ? Icons.two_wheeler_rounded
                      : Icons.directions_car_rounded,
                  value: eta,
                ),
                const OjekSpecTile(
                  icon: Icons.route_rounded,
                  value: '3.4 km',
                ),
                OjekSpecTile(
                  icon: Icons.payments_outlined,
                  value: fare,
                ),
              ],
            ),
            const SizedBox(height: OjekSpacing.md),
            OjekButton(
              label: sheetL10n.requestVehicle(vehicleLabel, fare),
              expanded: true,
              size: OjekButtonSize.lg,
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(sheetL10n.mockRequestSent(vehicleLabel, _destination)),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    final l10n = context.l10n;

    final navItems = <OjekNavItem>[
      OjekNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      OjekNavItem(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: l10n.navActivity,
      ),
      OjekNavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: l10n.navAccount,
      ),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, -0.35),
            colors: [colors.headerGlow, colors.bgCanvas],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: switch (_navIndex) {
                  0 => _buildRideTab(colors),
                  1 => OjekEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.activityEmptyTitle,
                      description: l10n.activityEmptyDesc,
                    ),
                  _ => _buildAccountTab(colors),
                },
              ),
              OjekBottomNav(
                items: navItems,
                selectedIndex: _navIndex,
                onChanged: (index) => setState(() => _navIndex = index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRideTab(OjekColors colors) {
    final l10n = context.l10n;
    final motorbikeFare = _formatIdr(_estimateFareIdr(3.4, RideVehicle.motorbike));
    final carFare = _formatIdr(_estimateFareIdr(3.4, RideVehicle.car));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OjekSpacing.md,
        OjekSpacing.lg,
        OjekSpacing.md,
        OjekSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.whereToToday,
            style: OjekTypography.display.copyWith(color: colors.inkPrimary),
          ),
          const SizedBox(height: OjekSpacing.md),
          OjekSearchField(
            controller: _searchController,
            hint: l10n.searchDestination,
            onChanged: (value) => setState(() {
              _query = value;
              if (value.trim().isNotEmpty) {
                _destination = value.trim();
              }
            }),
            onClear: _query.isEmpty
                ? null
                : () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _destination = 'Mall Kelapa Gading';
                    });
                  },
          ),
          const SizedBox(height: OjekSpacing.lg),
          OjekRouteHeader(
            originTitle: l10n.currentLocation,
            originAddress: 'Jl. Boulevard Barat Raya',
            destinationTitle: l10n.destination,
            destinationAddress: _destination,
          ),
          const SizedBox(height: OjekSpacing.md),
          Expanded(
            child: _RideOptionTile(
              icon: Icons.two_wheeler_rounded,
              title: l10n.motorbike,
              meta: l10n.motorbikeMeta,
              fare: motorbikeFare,
              selected: _vehicle == RideVehicle.motorbike,
              onTap: () => _selectAndConfirm(RideVehicle.motorbike),
            ),
          ),
          const SizedBox(height: OjekSpacing.sm),
          Expanded(
            child: _RideOptionTile(
              icon: Icons.directions_car_rounded,
              title: l10n.car,
              meta: l10n.carMeta,
              fare: carFare,
              selected: _vehicle == RideVehicle.car,
              onTap: () => _selectAndConfirm(RideVehicle.car),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTab(OjekColors colors) {
    final l10n = context.l10n;
    final currentCode = widget.localeController.value.languageCode;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        OjekSpacing.md,
        OjekSpacing.lg,
        OjekSpacing.md,
        OjekSpacing.md,
      ),
      children: [
        Text(
          l10n.accountTitle,
          style: OjekTypography.display.copyWith(color: colors.inkPrimary),
        ),
        const SizedBox(height: OjekSpacing.lg),
        Text(
          l10n.languageLabel,
          style: OjekTypography.title.copyWith(color: colors.inkPrimary),
        ),
        const SizedBox(height: OjekSpacing.sm),
        Wrap(
          spacing: OjekSpacing.xs,
          children: [
            OjekChip(
              label: l10n.languageEnglish,
              selected: currentCode == 'en',
              onTap: () => widget.localeController.setLocale(const Locale('en')),
            ),
            OjekChip(
              label: l10n.languageIndonesian,
              selected: currentCode == 'id',
              onTap: () => widget.localeController.setLocale(const Locale('id')),
            ),
          ],
        ),
      ],
    );
  }
}

class _RideOptionTile extends StatelessWidget {
  const _RideOptionTile({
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
        borderRadius: BorderRadius.circular(OjekRadius.lg),
        side: BorderSide(
          color: selected ? colors.primaryAction : colors.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(OjekSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    icon,
                    size: 32,
                    color: selected ? colors.inkPrimary : colors.inkSecondary,
                  ),
                  Text(
                    fare,
                    style: OjekTypography.telemetry.copyWith(
                      color: selected ? colors.inkPrimary : colors.inkSecondary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OjekTypography.title.copyWith(color: colors.inkPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
