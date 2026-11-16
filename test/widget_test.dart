import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';
import 'package:ojekkit_mobile/features/home/widgets/route_prompt_panel.dart';
import 'package:ojekkit_mobile/features/map/ojek_map_view.dart';
import 'package:ojekkit_mobile/main.dart';

void main() {
  testWidgets('HomePage shows OSM map, reveals Motorbike/Car on destination select, and swipes to book', (
    tester,
  ) async {
    await tester.pumpWidget(const OjekKitApp());

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.byType(OjekMapView), findsOneWidget);
    expect(find.byType(RoutePromptPanel), findsOneWidget);
    expect(find.text('Motorbike'), findsNothing);
    expect(find.text('Car'), findsNothing);

    await tester.tap(find.byTooltip('Use current GPS'));
    await tester.pumpAndSettle();
    expect(find.text('Jl. Boulevard Barat Raya'), findsNWidgets(2));

    await tester.tap(find.text('Mall Kelapa Gading'));
    await tester.pumpAndSettle();

    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);
    expect(find.byType(OjekSwipeButton), findsOneWidget);
    expect(find.text('Pesan · Rp13.500'), findsOneWidget);

    await tester.tap(find.text('Car'));
    await tester.pumpAndSettle();
    expect(find.text('Pesan · Rp28.500'), findsOneWidget);

    await tester.drag(find.byIcon(Icons.arrow_forward_rounded), const Offset(700, 0));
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
