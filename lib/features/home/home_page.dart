import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/models/ride_models.dart';
import 'package:ojekkit_mobile/features/home/widgets/place_suggestions_overlay.dart';
import 'package:ojekkit_mobile/features/home/widgets/ride_selection_panel.dart';
import 'package:ojekkit_mobile/features/home/widgets/route_prompt_panel.dart';
import 'package:ojekkit_mobile/features/map/ojek_map_view.dart';
import 'package:ojekkit_mobile/features/map/services/geocoding_service.dart';
import 'package:ojekkit_mobile/features/map/services/location_service.dart';
import 'package:ojekkit_mobile/features/map/services/routing_service.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

enum _ActiveSearchField { pickup, destination }

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.localeController,
    required this.isDark,
    required this.onToggleTheme,
    this.locationService,
    this.geocodingService,
    this.routingService,
  });

  final OjekLocaleController localeController;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final LocationService? locationService;
  final GeocodingService? geocodingService;
  final RoutingService? routingService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _pickupController = TextEditingController();
  final _searchController = TextEditingController();
  final _pickupFocus = FocusNode();
  final _searchFocus = FocusNode();

  late final LocationService _locationService =
      widget.locationService ?? GeolocatorLocationService();
  late final GeocodingService _geocodingService =
      widget.geocodingService ?? PhotonGeocodingService();
  late final RoutingService _routingService =
      widget.routingService ?? OsrmRoutingService();

  Timer? _searchDebounce;
  _ActiveSearchField? _activeField;
  List<PlaceSuggestion> _suggestions = const [];
  bool _isSearching = false;
  bool _isLocating = false;

  RideVehicle _vehicle = RideVehicle.motorbike;
  LatLng _pickupCoords = pickupLocation;
  bool _hasValidPickup = false;
  String? _pickupAddress;
  String? _destinationName;
  LatLng? _destinationCoords;
  List<LatLng> _routePoints = const [];
  double _distanceKm = 3.4;
  bool _scheduleLater = false;
  int _navIndex = 0;
  final List<TripRecord> _trips = [];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _pickupController.dispose();
    _searchController.dispose();
    _pickupFocus.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _useCurrentGpsPickup() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final coords = await _locationService.getCurrentPosition();
      final address = await _geocodingService.reverse(coords);
      if (!mounted) return;
      _pickupController.text = address;
      setState(() {
        _pickupCoords = coords;
        _hasValidPickup = true;
        _pickupAddress = address;
        _suggestions = const [];
      });
      await _refreshRoute();
    } on LocationFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Unable to determine GPS location.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _onSearchQueryChanged(_ActiveSearchField field, String value) {
    final trimmed = value.trim();
    setState(() {
      _activeField = field;
      if (field == _ActiveSearchField.pickup) {
        _pickupAddress = trimmed.isEmpty ? null : trimmed;
        _hasValidPickup = false;
        _routePoints = const [];
      } else {
        _destinationName = trimmed.isEmpty ? null : trimmed;
        _destinationCoords = null;
        _routePoints = const [];
      }
    });

    _searchDebounce?.cancel();
    if (trimmed.length < 2) {
      setState(() {
        _suggestions = const [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final results = await _geocodingService.search(trimmed, bias: _pickupCoords);
        if (!mounted) return;
        setState(() {
          _suggestions = results;
          _isSearching = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _suggestions = const [];
          _isSearching = false;
        });
      }
    });
  }

  Future<void> _selectSuggestion(PlaceSuggestion item) async {
    final field = _activeField ?? _ActiveSearchField.destination;
    FocusScope.of(context).unfocus();

    setState(() {
      _suggestions = const [];
      _isSearching = false;
      if (field == _ActiveSearchField.pickup) {
        _pickupController.text = item.name;
        _pickupAddress = item.name;
        _pickupCoords = item.location;
        _hasValidPickup = true;
      } else {
        _searchController.text = item.name;
        _destinationName = item.name;
        _destinationCoords = item.location;
      }
    });

    await _refreshRoute();
  }

  Future<void> _selectQuickPlace(QuickPlace place) async {
    FocusScope.of(context).unfocus();
    _searchController.text = place.name;
    setState(() {
      _suggestions = const [];
      _isSearching = false;
      _destinationName = place.name;
      _destinationCoords = place.location;
      _distanceKm = place.distanceKm;
    });
    await _refreshRoute();
  }

  void _clearDestination() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _destinationName = null;
      _destinationCoords = null;
      _routePoints = const [];
      _suggestions = const [];
      _isSearching = false;
    });
  }

  Future<void> _refreshRoute() async {
    final dest = _destinationCoords;
    if (dest == null) return;
    final result = await _routingService.route(_pickupCoords, dest);
    if (!mounted) return;
    setState(() {
      _routePoints = result.points;
      _distanceKm = result.distanceKm;
    });
  }

  void _confirmCurrentRide() {
    final destination = _destinationName;
    if (destination == null || destination.isEmpty) return;

    final l10n = context.l10n;
    final fare = formatIdr(estimateFareIdr(_distanceKm, _vehicle));
    final vehicleLabel = _vehicle == RideVehicle.motorbike ? l10n.motorbike : l10n.car;

    setState(() {
      _trips.insert(
        0,
        TripRecord(vehicle: _vehicle, destination: destination, fare: fare),
      );
      _navIndex = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(l10n.mockRequestSent(vehicleLabel, destination)),
      ),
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
    final isRouteReady = _hasValidPickup && _destinationCoords != null;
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
                    pickupFocus: _pickupFocus,
                    destinationFocus: _searchFocus,
                    pickupHint: l10n.setPickupHint,
                    destinationHint: l10n.searchDestination,
                    whenLabel: whenLabel,
                    hasDestinationText: hasDestination,
                    hasPickupText: hasPickup,
                    isLocating: _isLocating,
                    onPickupChanged: (v) =>
                        _onSearchQueryChanged(_ActiveSearchField.pickup, v),
                    onUseCurrentGps: _useCurrentGpsPickup,
                    onDestinationChanged: (v) =>
                        _onSearchQueryChanged(_ActiveSearchField.destination, v),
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
                pickup: _pickupCoords,
                destination: _destinationCoords,
                routePoints: _routePoints,
                fleet: mockFleet,
                bottomOverlayPadding: isRouteReady ? 336 : 116,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: PlaceSuggestionsOverlay(
                  suggestions: _suggestions,
                  isLoading: _isSearching,
                  onSelect: _selectSuggestion,
                ),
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
                                      onSelectVehicle: (v) => setState(() => _vehicle = v),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        OjekSpacing.md,
                                        OjekSpacing.xs,
                                        OjekSpacing.md,
                                        OjekSpacing.md,
                                      ),
                                      child: OjekSwipeButton(
                                        label: l10n.swipeToBook,
                                        onConfirmed: _confirmCurrentRide,
                                      ),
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
    required this.pickupFocus,
    required this.destinationFocus,
    required this.pickupHint,
    required this.destinationHint,
    required this.whenLabel,
    required this.hasDestinationText,
    required this.hasPickupText,
    required this.isLocating,
    required this.onPickupChanged,
    required this.onUseCurrentGps,
    required this.onDestinationChanged,
    required this.onClearDestination,
    required this.onWhenTap,
  });

  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final FocusNode pickupFocus;
  final FocusNode destinationFocus;
  final String pickupHint;
  final String destinationHint;
  final String whenLabel;
  final bool hasDestinationText;
  final bool hasPickupText;
  final bool isLocating;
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
                    focusNode: pickupFocus,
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
                if (isLocating)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(colors.brandAccent),
                      ),
                    ),
                  )
                else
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
