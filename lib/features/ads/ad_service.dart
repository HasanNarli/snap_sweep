import 'package:flutter_riverpod/flutter_riverpod.dart';

enum RewardOutcome {
  // Watched to the end; grant the bonus.
  earned,
  // Closed early; no bonus.
  dismissed,
  // No consent, no fill or no network.
  unavailable,
}

// Rewarded ads and the privacy consent they need; faked in tests.
abstract interface class AdService {
  // Asks for consent when required, then loads and shows one rewarded ad.
  Future<RewardOutcome> showRewarded();

  // Users in consent regions (EEA, UK...) must be able to change their choice.
  Future<bool> privacyOptionsRequired();

  Future<void> showPrivacyOptions();
}

// Overridden in main() with the real implementation.
final adServiceProvider = Provider<AdService>(
  (ref) => throw UnimplementedError('adServiceProvider not overridden'),
);

// Whether settings should show the "Privacy choices" row.
final privacyOptionsRequiredProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(adServiceProvider).privacyOptionsRequired(),
);
