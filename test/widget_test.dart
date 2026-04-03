import 'package:flutter_test/flutter_test.dart';

import 'package:carbon_cavalieri/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SplashScreenApp());

    // Verify app launches
    expect(find.text('RC Carbon Cavalieri'), findsOneWidget);
  });
}
