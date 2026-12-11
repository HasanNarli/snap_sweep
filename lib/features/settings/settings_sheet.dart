import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/extensions/context_x.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/grouped_section.dart';
import '../premium/premium_provider.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final restored = await ref.read(premiumProvider.notifier).restore();
    messenger.showSnackBar(
      SnackBar(content: Text(restored ? l10n.restoreDone : l10n.restoreNone)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.settingsTitle,
                style: context.theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              GroupedSection(
                children: [
                  GroupedRow(
                    icon: Icons.restore_rounded,
                    title: l10n.settingsRestore,
                    onTap: () => _restore(context, ref),
                  ),
                  GroupedRow(
                    icon: Icons.privacy_tip_outlined,
                    title: l10n.settingsPrivacy,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.openUrl(AppConfig.privacyPolicyUrl);
                    },
                  ),
                  // TODO(phase-7): open the store listing once the app is live.
                  GroupedRow(
                    icon: Icons.star_outline_rounded,
                    title: l10n.settingsRate,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.showComingSoon();
                    },
                  ),
                  GroupedRow(
                    icon: Icons.mail_outline_rounded,
                    title: l10n.settingsContact,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.openEmail(
                        AppConfig.supportEmail,
                        subject: l10n.appTitle,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
