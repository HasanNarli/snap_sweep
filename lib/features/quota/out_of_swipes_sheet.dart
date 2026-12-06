import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/config/app_config.dart';
import '../../core/extensions/context_x.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/grouped_section.dart';
import '../ads/ad_service.dart';
import '../premium/paywall_sheet.dart';
import 'daily_quota.dart';

// True when a rewarded ad added swipes, so the caller can start a session.
Future<bool> showOutOfSwipesSheet(BuildContext context) async {
  final earned = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _OutOfSwipesSheet(),
  );
  return earned ?? false;
}

// Shown when today's free swipes are used up.
class _OutOfSwipesSheet extends ConsumerStatefulWidget {
  const _OutOfSwipesSheet();

  @override
  ConsumerState<_OutOfSwipesSheet> createState() => _OutOfSwipesSheetState();
}

class _OutOfSwipesSheetState extends ConsumerState<_OutOfSwipesSheet> {
  bool _loading = false;
  bool _unavailable = false;

  Future<void> _watchAd() async {
    setState(() {
      _loading = true;
      _unavailable = false;
    });
    final outcome = await ref.read(adServiceProvider).showRewarded();
    if (!mounted) return;

    if (outcome == RewardOutcome.earned &&
        ref.read(dailyQuotaProvider.notifier).addAdBonus()) {
      HapticFeedback.mediumImpact();
      final messenger = ScaffoldMessenger.of(context);
      final text = context.l10n.adRewardEarned(AppConfig.rewardedAdBonus);
      Navigator.of(context).pop(true);
      messenger.showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    setState(() {
      _loading = false;
      _unavailable = outcome == RewardOutcome.unavailable;
    });
  }

  void _goPro() {
    final navigator = Navigator.of(context)..pop(false);
    showPaywall(navigator.context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    final reset = untilMidnight(ref.read(clockProvider)());
    final canWatchAd = ref.watch(
      dailyQuotaProvider.select((quota) => quota.canWatchAd),
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconTile(
                icon: Icons.hourglass_bottom_rounded,
                size: 64,
                round: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.outOfSwipesTitle, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                canWatchAd
                    ? l10n.outOfSwipesBody(reset.inHours, reset.inMinutes % 60)
                    : l10n.outOfSwipesAdLimit,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(fontSize: 14),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (canWatchAd) ...[
                FilledButton.icon(
                  onPressed: _loading ? null : _watchAd,
                  icon: _loading
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.onCta,
                          ),
                        )
                      : const Icon(Icons.play_circle_outline_rounded, size: 20),
                  label: Text(
                    _loading
                        ? l10n.outOfSwipesAdLoading
                        : l10n.outOfSwipesWatchAd(AppConfig.rewardedAdBonus),
                  ),
                ),
                if (_unavailable)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      l10n.outOfSwipesAdUnavailable,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.delete,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: palette.label,
                  side: BorderSide(color: palette.border),
                  shape: const StadiumBorder(),
                  textStyle: textTheme.labelLarge,
                ),
                onPressed: _loading ? null : _goPro,
                icon: Icon(
                  Icons.workspace_premium_outlined,
                  size: 18,
                  color: palette.accent,
                ),
                label: Text(l10n.outOfSwipesGoPro),
              ),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: Text(l10n.notNow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
