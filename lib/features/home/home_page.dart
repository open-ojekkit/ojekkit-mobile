import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/models/ride_models.dart';
import 'package:ojekkit_mobile/features/home/widgets/ride_selection_panel.dart';
import 'package:ojekkit_mobile/features/home/widgets/route_prompt_panel.dart';
import 'package:ojekkit_mobile/features/map/ojek_map_view.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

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
  final _pickupController = TextEditingController();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  RideVehicle _vehicle = RideVehicle.motorbike;
  String? _pickupAddress;
  String? _destinationName;
  LatLng? _destinationCoords;
  double _distanceKm = 3.4;
  bool _scheduleLater = false;
  int _navIndex = 0;
  final List<TripRecord> _trips = [];

  @override
  void dispose() {
    _pickupController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _useCurrentGpsPickup() {
    const gpsAddress = 'Jl. Boulevard Barat Raya';
    _pickupController.text = gpsAddress;
    setState(() => _pickupAddress = gpsAddress);
  }

  void _selectQuickPlace(QuickPlace place) {
    _searchController.text = place.name;
    setState(() {
      _destinationName = place.name;
      _destinationCoords = place.location;
      _distanceKm = place.distanceKm;
    });
  }

  void _clearDestination() {
    _searchController.clear();
    setState(() {
      _destinationName = null;
      _destinationCoords = null;
    });
  }

  void _onVehicleSelected(RideVehicle vehicle) {
    setState(() => _vehicle = vehicle);
    final destination = _destinationName;
    if (destination == null || destination.isEmpty) return;

    final l10n = context.l10n;
    final fare = formatIdr(estimateFareIdr(_distanceKm, vehicle));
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
              originAddress: _pickupAddress ?? 'Jl. Boulevard Barat Raya',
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
                    TripRecord(vehicle: vehicle, destination: destination, fare: fare),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey<int>(_navIndex),
                child: switch (_navIndex) {
                  0 => _buildHomeTab(colors),
                  1 => _buildActivityTab(colors),
                  _ => _buildAccountTab(colors),
                },
              ),
            ),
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
    final hasPickup = _pickupAddress != null && _pickupAddress!.isNotEmpty;
    final hasDestination = _destinationName != null && _destinationName!.isNotEmpty;
    final isRouteReady = hasPickup && hasDestination;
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
                OjekSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.whereToToday,
                    style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                  ),
                  const SizedBox(height: OjekSpacing.xs),
                  _CombinedRouteInput(
                    pickupController: _pickupController,
                    destinationController: _searchController,
                    destinationFocus: _searchFocus,
                    pickupHint: l10n.setPickupHint,
                    destinationHint: l10n.searchDestination,
                    whenLabel: whenLabel,
                    hasDestinationText: hasDestination,
                    hasPickupText: hasPickup,
                    onPickupChanged: (value) => setState(() {
                      final trimmed = value.trim();
                      _pickupAddress = trimmed.isEmpty ? null : trimmed;
                    }),
                    onUseCurrentGps: _useCurrentGpsPickup,
                    onDestinationChanged: (value) => setState(() {
                      final trimmed = value.trim();
                      _destinationName = trimmed.isEmpty ? null : trimmed;
                      _destinationCoords =
                          trimmed.isEmpty ? null : const LatLng(-6.1650, 106.8900);
                      _distanceKm = 4.2;
                    }),
                    onClearDestination: _clearDestination,
                    onWhenTap: () => setState(() => _scheduleLater = !_scheduleLater),
                  ),
                  const SizedBox(height: OjekSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: quickPlaces.map((place) {
                        return Padding(
                          padding: const EdgeInsets.only(right: OjekSpacing.xs),
                          child: OjekChip(
                            label: place.name,
                            selected: _destinationName == place.name,
                            onTap: () => _selectQuickPlace(place),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              OjekMapView(
                pickup: pickupLocation,
                destination: _destinationCoords,
                fleet: mockFleet,
                bottomOverlayPadding: isRouteReady ? 264 : 116,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(OjekRadius.sheet),
                    ),
                    border: Border(top: BorderSide(color: colors.borderSubtle)),
                  ),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutExpo,
                    alignment: Alignment.bottomCenter,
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
                        RoutePromptPanel(
                          pickupLabel: l10n.pickup,
                          destinationLabel: l10n.destination,
                          emptyText: '—',
                          pickupAddress: _pickupAddress,
                          destinationAddress: _destinationName,
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          switchInCurve: Curves.easeOutExpo,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) => FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.08),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                          child: isRouteReady
                              ? Column(
                                  key: const ValueKey('ride_options'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Divider(height: 1, color: colors.borderSubtle),
                                    RideSelectionPanel(
                                      distanceKm: _distanceKm,
                                      selectedVehicle: _vehicle,
                                      onSelectVehicle: _onVehicleSelected,
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(key: ValueKey('ride_empty')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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

class _CombinedRouteInput extends StatelessWidget {
  const _CombinedRouteInput({
    required this.pickupController,
    required this.destinationController,
    required this.destinationFocus,
    required this.pickupHint,
    required this.destinationHint,
    required this.whenLabel,
    required this.hasDestinationText,
    required this.hasPickupText,
    required this.onPickupChanged,
    required this.onUseCurrentGps,
    required this.onDestinationChanged,
    required this.onClearDestination,
    required this.onWhenTap,
  });

  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final FocusNode destinationFocus;
  final String pickupHint;
  final String destinationHint;
  final String whenLabel;
  final bool hasDestinationText;
  final bool hasPickupText;
  final ValueChanged<String> onPickupChanged;
  final VoidCallback onUseCurrentGps;
  final ValueChanged<String> onDestinationChanged;
  final VoidCallback onClearDestination;
  final VoidCallback onWhenTap;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(OjekRadius.md),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 46,
            child: Row(
              children: [
                const SizedBox(width: OjekSpacing.sm),
                Icon(Icons.trip_origin_rounded, size: 16, color: colors.accentLive),
                const SizedBox(width: OjekSpacing.xs),
                Expanded(
                  child: TextField(
                    controller: pickupController,
                    onChanged: onPickupChanged,
                    style: OjekTypography.body.copyWith(color: colors.inkPrimary),
                    decoration: InputDecoration(
                      hintText: pickupHint,
                      hintStyle: OjekTypography.body.copyWith(color: colors.inkMuted),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.my_location_rounded,
                    size: 18,
                    color: hasPickupText ? colors.accentLive : colors.primaryAction,
                  ),
                  tooltip: 'Use current GPS',
                  onPressed: onUseCurrentGps,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.borderSubtle),
          SizedBox(
            height: 46,
            child: Row(
              children: [
                const SizedBox(width: OjekSpacing.sm),
                Icon(Icons.location_on_outlined, size: 18, color: colors.danger),
                const SizedBox(width: OjekSpacing.xs),
                Expanded(
                  child: TextField(
                    controller: destinationController,
                    focusNode: destinationFocus,
                    onChanged: onDestinationChanged,
                    style: OjekTypography.body.copyWith(color: colors.inkPrimary),
                    decoration: InputDecoration(
                      hintText: destinationHint,
                      hintStyle: OjekTypography.body.copyWith(color: colors.inkMuted),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (hasDestinationText)
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 18, color: colors.inkSecondary),
                    onPressed: onClearDestination,
                  ),
                Container(width: 1, height: 22, color: colors.borderSubtle),
                InkWell(
                  onTap: onWhenTap,
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(OjekRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: OjekSpacing.sm, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule_rounded, size: 15, color: colors.primaryAction),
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
          ),
        ],
      ),
    );
  }
}
