import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/premium/premium_provider.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // TESTER_PRO is off in tests, so even a TestFlight install stays free.
  test('the TestFlight flag alone never unlocks Pro', () async {
    final container = ProviderContainer(
      overrides: [
        ...await testOverrides(),
        testFlightProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(premiumProvider), isFalse);
  });
}
