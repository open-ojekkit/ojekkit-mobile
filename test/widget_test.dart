import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';
import 'package:ojekkit_mobile/features/home/widgets/route_prompt_panel.dart';
import 'package:ojekkit_mobile/features/map/ojek_map_view.dart';
import 'package:ojekkit_mobile/main.dart';

void main() {
  testWidgets('HomePage shows OSM map, reveals Motorbike/Car on destination select, and books ride', (
    tester,
  ) async {
    await tester.pumpWidget(const OjekKitApp());

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.byType(OjekMapView), findsOneWidget);
    expect(find.byType(RoutePromptPanel), findsOneWidget);
    expect(find.text('Set pickup location'), findsOneWidget);
    expect(find.text('Motorbike'), findsNothing);
    expect(find.text('Car'), findsNothing);

    await tester.tap(find.byTooltip('Use current GPS'));
    await tester.pumpAndSettle();
    expect(find.text('Jl. Boulevard Barat Raya'), findsNWidgets(2));

    await tester.tap(find.text('Mall Kelapa Gading'));
    await tester.pumpAndSettle();

    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);
    expect(find.text('Rp13.500'), findsOneWidget);
    expect(find.text('Rp28.500'), findsOneWidget);

    await tester.tap(find.text('Car'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Car'), findsOneWidget);
    await tester.tap(find.text('Request Car · Rp28.500'));
    await tester.pumpAndSettle();

    final messenger = ScaffoldMessenger.of(tester.element(find.byType(HomePage)));
    messenger.clearSnackBars();
    await tester.pumpAndSettle();

    expect(find.text('Mall Kelapa Gading'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
  });
}
