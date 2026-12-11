import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../utils/format_bytes.dart';

extension ContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  String get localeTag => Localizations.localeOf(this).toLanguageTag();

  String formatSize(int bytes) => formatBytes(bytes, localeTag);

  // "1.2 GB" -> ("1.2", "GB") for number/unit styling.
  (String, String) formatSizeParts(int bytes) {
    final text = formatSize(bytes);
    final split = text.lastIndexOf(' ');
    return (text.substring(0, split), text.substring(split + 1));
  }

  // Opens a web page in an in-app browser sheet.
  Future<void> openUrl(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

  // Opens the mail app with a new message.
  Future<void> openEmail(String address, {String? subject}) => launchUrl(
    Uri(
      scheme: 'mailto',
      path: address,
      query: subject == null ? null : 'subject=${Uri.encodeComponent(subject)}',
    ),
  );

  void showComingSoon() {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
  }
}
