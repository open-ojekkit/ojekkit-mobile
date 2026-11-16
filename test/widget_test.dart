import 'package:flutter_test/flutter_test.dart';
import 'package:ojekkit_mobile/main.dart';

void main() {
  testWidgets('HomePage displays Motorbike/Car options and switches language', (tester) async {
    await tester.pumpWidget(const OjekKitApp());

    expect(find.text('Where to today?'), findsOneWidget);
    expect(find.text('Motorbike'), findsOneWidget);
    expect(find.text('Car'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();

    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('Mau ke mana hari ini?'), findsOneWidget);
    expect(find.text('Motor'), findsOneWidget);
    expect(find.text('Mobil'), findsOneWidget);
  });
}
