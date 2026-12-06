import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/config/app_config.dart';
import '../../core/storage/preferences.dart';

@immutable
class DailyQuota {
  const DailyQuota({
    required this.day,
    required this.used,
    this.bonus = 0,
    this.adsWatched = 0,
  });

  final String day;
  final int used;

  // Extra swipes earned today from rewarded ads.
  final int bonus;
  final int adsWatched;

  int get limit => AppConfig.freeDailySwipes + bonus;
  int get remaining => (limit - used).clamp(0, limit);
  bool get isExhausted => remaining == 0;
  bool get canWatchAd => adsWatched < AppConfig.maxRewardedAdsPerDay;

  DailyQuota copyWith({int? used, int? bonus, int? adsWatched}) => DailyQuota(
    day: day,
    used: used ?? this.used,
    bonus: bonus ?? this.bonus,
    adsWatched: adsWatched ?? this.adsWatched,
  );
}

final dailyQuotaProvider = NotifierProvider<DailyQuotaNotifier, DailyQuota>(
  DailyQuotaNotifier.new,
);

// One swipe = one decision. Undo refunds it. Resets at local midnight.
class DailyQuotaNotifier extends Notifier<DailyQuota> {
  static const _dayKey = 'quota_day';
  static const _usedKey = 'quota_used';
  static const _bonusKey = 'quota_bonus';
  static const _adsKey = 'quota_ads';

  @override
  DailyQuota build() {
    final listener = AppLifecycleListener(onResume: ensureToday);
    ref.onDispose(listener.dispose);

    final prefs = ref.read(sharedPreferencesProvider);
    final today = _today();
    if (prefs.getString(_dayKey) != today) {
      return DailyQuota(day: today, used: 0);
    }
    return DailyQuota(
      day: today,
      used: prefs.getInt(_usedKey) ?? 0,
      bonus: prefs.getInt(_bonusKey) ?? 0,
      adsWatched: prefs.getInt(_adsKey) ?? 0,
    );
  }

  // Rolls over to a fresh quota after midnight.
  void ensureToday() {
    final today = _today();
    if (state.day != today) _save(DailyQuota(day: today, used: 0));
  }

  void consume() {
    ensureToday();
    _save(state.copyWith(used: state.used + 1));
  }

  void refund() {
    ensureToday();
    if (state.used == 0) return;
    _save(state.copyWith(used: state.used - 1));
  }

  // A rewarded ad was watched to the end. False once today's ads are used up.
  bool addAdBonus() {
    ensureToday();
    if (!state.canWatchAd) return false;
    _save(
      state.copyWith(
        bonus: state.bonus + AppConfig.rewardedAdBonus,
        adsWatched: state.adsWatched + 1,
      ),
    );
    return true;
  }

  String _today() => dayKey(ref.read(clockProvider)());

  void _save(DailyQuota quota) {
    state = quota;
    ref.read(sharedPreferencesProvider)
      ..setString(_dayKey, quota.day)
      ..setInt(_usedKey, quota.used)
      ..setInt(_bonusKey, quota.bonus)
      ..setInt(_adsKey, quota.adsWatched);
  }
}
