import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';
import 'package:ojekkit_mobile/features/home/widgets/route_prompt_panel.dart';
import 'package:ojekkit_mobile/features/map/ojek_map_view.dart';
import 'package:ojekkit_mobile/features/map/services/geocoding_service.dart';
import 'package:ojekkit_mobile/features/map/services/location_service.dart';
import 'package:ojekkit_mobile/features/map/services/routing_service.dart';
import 'package:ojekkit_mobile/l10n/app_localizations.dart';
import 'package:ojekkit_mobile/l10n/locale_controller.dart';

class _FakeLocationService implements LocationService {
  @override
  Future<LatLng> getCurrentPosition() async => const LatLng(-6.1525, 106.9001);
}

class _FakeGeocodingService implements GeocodingService {
  @override
  Future<String> reverse(LatLng point) async => 'Jl. Boulevard Barat Raya';

  @override
  Future<List<PlaceSuggestion>> search(String query, {LatLng? bias}) async {
    return const [
      PlaceSuggestion(
        name: 'Lippo Mall Karawaci',
        subtitle: 'Tangerang, Banten',
        location: LatLng(-6.2281, 106.6095),
      ),
    ];
  }
}

class _FakeRoutingService implements RoutingService {
  @override
  Future<RouteResult> route(LatLng pickup, LatLng destination) async {
    return RouteResult(
      points: [pickup, destination],
      distanceKm: 3.4,
      durationMinutes: 10,
    );
  }
}

void main() {
  testWidgets('HomePage integrates GPS pickup, place search, OSRM routing, and swipe booking', (
    tester,
  ) async {
    final localeController = OjekLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: localeController,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: OjekTheme.dark(),
          home: HomePage(
            localeController: localeController,
            isDark: true,
            onToggleTheme: () {},
            locationService: _FakeLocationService(),
            geocodingService: _FakeGeocodingService(),
            routingService: _FakeRoutingService(),
          ),
        ),
      ),
    );

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.byType(OjekMapView), findsOneWidget);
    expect(find.byType(RoutePromptPanel), findsOneWidget);

    await tester.tap(find.byTooltip('Use current GPS'));
    await tester.pumpAndSettle();
    expect(find.text('Jl. Boulevard Barat Raya'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).last, 'karawaci');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Lippo Mall Karawaci'), findsOneWidget);
    await tester.tap(find.text('Lippo Mall Karawaci'));
    await tester.pumpAndSettle();

    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);
    expect(find.byType(OjekSwipeButton), findsOneWidget);

    await tester.drag(find.byIcon(Icons.arrow_forward_rounded), const Offset(700, 0));
    await tester.pumpAndSettle();

    final messenger = ScaffoldMessenger.of(tester.element(find.byType(HomePage)));
    messenger.clearSnackBars();
    await tester.pumpAndSettle();

    expect(find.text('Lippo Mall Karawaci'), findsOneWidget);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();

    expect(find.text('Manage Profile'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();

    expect(find.text('Saya'), findsOneWidget);
  });
}
