import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/features/home/home_page.dart';
import 'package:ojekkit_mobile/main.dart';

void main() {
  testWidgets('HomePage books ride, updates Activity, and switches language', (tester) async {
    await tester.pumpWidget(const OjekKitApp());

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.text('Choose your ride'), findsOneWidget);
    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);

    await tester.tap(find.text('Mall Kelapa Gading'));
    await tester.pumpAndSettle();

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
