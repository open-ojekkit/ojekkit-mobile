import 'package:flutter_test/flutter_test.dart';
import 'package:ojekkit_mobile/main.dart';

void main() {
  testWidgets('HomePage compares Motorbike and Car options and renders bottom nav', (tester) async {
    await tester.pumpWidget(const OjekKitApp());

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);
    expect(find.text('Rp13.500'), findsOneWidget);
    expect(find.text('Rp28.500'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Ride'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.text('Car'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Car'), findsOneWidget);
  });
}
