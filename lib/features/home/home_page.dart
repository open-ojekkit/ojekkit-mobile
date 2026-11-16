import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

enum RideVehicle { motorbike, car }

class _QuickPlace {
  const _QuickPlace(this.name, this.distanceKm);

  final String name;
  final double distanceKm;
}

class _TripRecord {
  const _TripRecord({
    required this.vehicle,
    required this.destination,
    required this.fare,
  });

  final RideVehicle vehicle;
  final String destination;
  final String fare;
}

const _quickPlaces = <_QuickPlace>[
  _QuickPlace('Mall Kelapa Gading', 3.4),
  _QuickPlace('Stasiun Gambir', 9.2),
  _QuickPlace('Grand Indonesia', 11.5),
];

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.localeController,
    required this.isDark,
    required this.onToggleTheme,
  });

  final OjekLocaleController localeController;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  RideVehicle _vehicle = RideVehicle.motorbike;
  String? _destination;
  double _distanceKm = 3.4;
  bool _scheduleLater = false;
  int _navIndex = 0;
  final List<_TripRecord> _trips = [];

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

  void _selectDestination(String name, double distanceKm) {
    _searchController.text = name;
    setState(() {
      _destination = name;
      _distanceKm = distanceKm;
    });
  }

  void _onVehicleTap(RideVehicle vehicle) {
    setState(() => _vehicle = vehicle);
    final destination = _destination;
    if (destination == null || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(context.l10n.selectDestinationHint),
        ),
      );
      return;
    }

    final l10n = context.l10n;
    final fare = _formatIdr(_estimateFareIdr(_distanceKm, vehicle));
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
              destinationAddress: destination,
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
                OjekSpecTile(
                  icon: Icons.route_rounded,
                  value: '${_distanceKm.toStringAsFixed(1)} km',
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
                setState(() {
                  _trips.insert(
                    0,
                    _TripRecord(vehicle: vehicle, destination: destination, fare: fare),
                  );
                  _navIndex = 1;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(sheetL10n.mockRequestSent(vehicleLabel, destination)),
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
      backgroundColor: colors.bgCanvas,
      body: Column(
        children: [
          Expanded(
            child: switch (_navIndex) {
              0 => _buildHomeTab(colors),
              1 => _buildActivityTab(colors),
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
    );
  }

  Widget _buildHomeTab(OjekColors colors) {
    final l10n = context.l10n;
    final hasDestination = _destination != null && _destination!.isNotEmpty;
    final motorbikePrice = hasDestination
        ? _formatIdr(_estimateFareIdr(_distanceKm, RideVehicle.motorbike))
        : l10n.fromFare('Rp5.000');
    final carPrice = hasDestination
        ? _formatIdr(_estimateFareIdr(_distanceKm, RideVehicle.car))
        : l10n.fromFare('Rp12.000');
    final whenLabel = _scheduleLater ? l10n.whenLater : l10n.whenNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.headerGlow, colors.surface],
            ),
            border: Border(bottom: BorderSide(color: colors.borderSubtle)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OjekSpacing.md,
                OjekSpacing.md,
                OjekSpacing.md,
                OjekSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.whereToToday,
                    style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                  ),
                  const SizedBox(height: OjekSpacing.sm),
                  _CombinedSearchBar(
                    controller: _searchController,
                    hint: l10n.searchDestination,
                    whenLabel: whenLabel,
                    onChanged: (value) => setState(() {
                      final trimmed = value.trim();
                      _destination = trimmed.isEmpty ? null : trimmed;
                      _distanceKm = 4.2;
                    }),
                    onWhenTap: () => setState(() => _scheduleLater = !_scheduleLater),
                  ),
                  const SizedBox(height: OjekSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _quickPlaces.map((place) {
                        return Padding(
                          padding: const EdgeInsets.only(right: OjekSpacing.xs),
                          child: OjekChip(
                            label: place.name,
                            selected: _destination == place.name,
                            onTap: () => _selectDestination(place.name, place.distanceKm),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: OjekSpacing.md),
                  RichText(
                    text: TextSpan(
                      style: OjekTypography.display.copyWith(color: colors.inkPrimary),
                      children: [
                        TextSpan(text: '${l10n.heroHeadline} '),
                        TextSpan(
                          text: l10n.heroSubline,
                          style: TextStyle(color: colors.accentLive),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              OjekSpacing.md,
              OjekSpacing.md,
              OjekSpacing.md,
              OjekSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chooseRideTitle,
                  style: OjekTypography.title.copyWith(color: colors.inkPrimary),
                ),
                const SizedBox(height: OjekSpacing.sm),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _BentoTile(
                          icon: Icons.two_wheeler_rounded,
                          title: l10n.motorbike,
                          subtitle: l10n.motorbikeMeta,
                          price: motorbikePrice,
                          selected: _vehicle == RideVehicle.motorbike && hasDestination,
                          tall: true,
                          onTap: () => _onVehicleTap(RideVehicle.motorbike),
                        ),
                      ),
                      const SizedBox(width: OjekSpacing.sm),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: _BentoTile(
                                icon: Icons.directions_car_rounded,
                                title: l10n.car,
                                subtitle: l10n.carMeta,
                                price: carPrice,
                                selected: _vehicle == RideVehicle.car && hasDestination,
                                onTap: () => _onVehicleTap(RideVehicle.car),
                              ),
                            ),
                            const SizedBox(height: OjekSpacing.sm),
                            Expanded(
                              child: _BentoTile(
                                icon: Icons.schedule_rounded,
                                title: l10n.scheduleTitle,
                                subtitle: l10n.scheduleMeta(whenLabel),
                                selected: _scheduleLater,
                                onTap: () => setState(() => _scheduleLater = !_scheduleLater),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTab(OjekColors colors) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: _trips.isEmpty
          ? OjekEmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.activityEmptyTitle,
              description: l10n.activityEmptyDesc,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                OjekSpacing.md,
                OjekSpacing.lg,
                OjekSpacing.md,
                OjekSpacing.md,
              ),
              children: [
                Text(
                  l10n.activityTitle,
                  style: OjekTypography.display.copyWith(color: colors.inkPrimary),
                ),
                const SizedBox(height: OjekSpacing.md),
                ..._trips.map((trip) {
                  final isBike = trip.vehicle == RideVehicle.motorbike;
                  return Column(
                    children: [
                      OjekListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.surfaceElevated,
                          child: Icon(
                            isBike ? Icons.two_wheeler_rounded : Icons.directions_car_rounded,
                            size: 18,
                            color: colors.inkPrimary,
                          ),
                        ),
                        title: trip.destination,
                        subtitle: isBike ? l10n.motorbike : l10n.car,
                        trailing: Text(
                          trip.fare,
                          style: OjekTypography.telemetry.copyWith(color: colors.inkPrimary),
                        ),
                      ),
                      Divider(height: 1, color: colors.borderSubtle),
                    ],
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildAccountTab(OjekColors colors) {
    final l10n = context.l10n;
    final currentCode = widget.localeController.value.languageCode;

    return SafeArea(
      bottom: false,
      child: ListView(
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
          OjekSwitch(
            label: l10n.appearanceLabel,
            value: widget.isDark,
            onChanged: (_) => widget.onToggleTheme(),
          ),
          Divider(height: 1, color: colors.borderSubtle),
          const SizedBox(height: OjekSpacing.md),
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
      ),
    );
  }
}

class _CombinedSearchBar extends StatelessWidget {
  const _CombinedSearchBar({
    required this.controller,
    required this.hint,
    required this.whenLabel,
    required this.onChanged,
    required this.onWhenTap,
  });

  final TextEditingController controller;
  final String hint;
  final String whenLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onWhenTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(OjekRadius.md),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          const SizedBox(width: OjekSpacing.sm),
          Icon(Icons.location_on_outlined, size: 20, color: colors.primaryAction),
          const SizedBox(width: OjekSpacing.xs),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: OjekTypography.body.copyWith(color: colors.inkPrimary),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: OjekTypography.body.copyWith(color: colors.inkMuted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Container(width: 1, height: 24, color: colors.borderSubtle),
          InkWell(
            onTap: onWhenTap,
            borderRadius: BorderRadius.horizontal(
              right: Radius.circular(OjekRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: OjekSpacing.sm, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule_rounded, size: 16, color: colors.primaryAction),
                  const SizedBox(width: 6),
                  Text(
                    whenLabel,
                    style: OjekTypography.caption.copyWith(
                      color: colors.inkPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.price,
    this.tall = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? price;
  final bool selected;
  final bool tall;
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
          padding: const EdgeInsets.all(OjekSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: (tall ? OjekTypography.title : OjekTypography.subtitle).copyWith(
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (price != null)
                    Flexible(
                      child: Text(
                        price!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OjekTypography.telemetry.copyWith(
                          color: selected ? colors.accentLive : colors.inkPrimary,
                          fontSize: tall ? 16 : 14,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(OjekRadius.sm),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: selected ? colors.inkPrimary : colors.inkSecondary,
                    ),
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
