import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('settings lists purchases, legal and contact rows', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(await testOverrides(onboarded: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    for (final row in [
      'Restore purchases',
      'Privacy policy',
      'Rate SnapSweep',
      'Contact us',
    ]) {
      expect(find.text(row), findsOneWidget);
    }
    expect(find.text('Privacy choices'), findsNothing);
  });
}
