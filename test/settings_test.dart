import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  Future<void> openSettings(WidgetTester tester, FakeAdService ads) async {
    await tester.pumpWidget(
      testApp(await testOverrides(ads: ads, onboarded: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('privacy choices appear where consent rules apply', (
    tester,
  ) async {
    final ads = FakeAdService(privacyRequired: true);
    await openSettings(tester, ads);

    await tester.tap(find.text('Privacy choices'));
    await tester.pumpAndSettle();
    expect(ads.privacyOptionsShown, 1);
  });

  testWidgets('privacy choices stay hidden elsewhere', (tester) async {
    await openSettings(tester, FakeAdService());
    expect(find.text('Restore purchases'), findsOneWidget);
    expect(find.text('Privacy choices'), findsNothing);
  });
}
