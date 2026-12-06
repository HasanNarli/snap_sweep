import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_service.dart';

// AdMob rewarded ads behind Google's consent SDK (UMP). Consent is asked only
// when the user taps "Watch an ad", never at launch.
class AdMobAdService implements AdService {
  // Real unit ids come from env/local.json; debug builds fall back to
  // Google's test units so development never touches live ads.
  static const _iosUnit = String.fromEnvironment('ADMOB_IOS_REWARDED_ID');
  static const _androidUnit = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
  );
  static const _iosTestUnit = 'ca-app-pub-3940256099942544/1712485313';
  static const _androidTestUnit = 'ca-app-pub-3940256099942544/5224354917';
  static const _loadTimeout = Duration(seconds: 15);

  bool _initialized = false;

  String? get _unitId {
    final configured = Platform.isIOS ? _iosUnit : _androidUnit;
    if (configured.isNotEmpty) return configured;
    if (kReleaseMode) return null;
    return Platform.isIOS ? _iosTestUnit : _androidTestUnit;
  }

  @override
  Future<RewardOutcome> showRewarded() async {
    final unitId = _unitId;
    if (unitId == null || !await _ensureConsent()) {
      return RewardOutcome.unavailable;
    }
    if (!_initialized) {
      await MobileAds.instance.initialize();
      _initialized = true;
    }
    final ad = await _load(unitId);
    if (ad == null) return RewardOutcome.unavailable;
    return _show(ad);
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    final status = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  @override
  Future<void> showPrivacyOptions() {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => done.complete());
    return done.future;
  }

  // Refreshes consent info and shows the form (and the iOS tracking prompt,
  // if set up in AdMob) only when the user's region requires it.
  Future<bool> _ensureConsent() async {
    final updated = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => updated.complete(true),
      (_) => updated.complete(false),
    );
    if (await updated.future) {
      final shown = Completer<void>();
      ConsentForm.loadAndShowConsentFormIfRequired((_) => shown.complete());
      await shown.future;
    }
    // An earlier choice still counts if the update failed offline.
    return ConsentInformation.instance.canRequestAds();
  }

  Future<RewardedAd?> _load(String unitId) {
    final loaded = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: loaded.complete,
        onAdFailedToLoad: (_) => loaded.complete(null),
      ),
    );
    return loaded.future.timeout(_loadTimeout, onTimeout: () => null);
  }

  Future<RewardOutcome> _show(RewardedAd ad) {
    final result = Completer<RewardOutcome>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        result.complete(
          earned ? RewardOutcome.earned : RewardOutcome.dismissed,
        );
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        result.complete(RewardOutcome.unavailable);
      },
    );
    ad.show(onUserEarnedReward: (_, _) => earned = true);
    return result.future;
  }
}
