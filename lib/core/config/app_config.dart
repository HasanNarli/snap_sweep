abstract final class AppConfig {
  static const freeDailySwipes = 20;
  static const cardThumbnailSize = 1080;
  static const gridThumbnailSize = 300;
  // Recent thumbnails kept in memory (card + grid sizes).
  static const thumbnailCacheSize = 60;
  // Cards decoded ahead of the one on top.
  static const prefetchAhead = 2;

  // Unlocks premium for testing: --dart-define-from-file=env/local.json.
  // Ignored in release builds so it can never ship.
  static const forcePremium = bool.fromEnvironment('FORCE_PREMIUM');

  // Legal pages, served by GitHub Pages from docs/.
  static const privacyPolicyUrl =
      'https://hasannarli.github.io/snap_sweep/privacy.html';
  static const termsUrl = 'https://hasannarli.github.io/snap_sweep/terms.html';
  static const supportEmail = 'hasannarli1905@gmail.com';
}
