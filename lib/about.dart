import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'language.dart';
import 'table_style.dart';

final _github = Uri.https('github.com', '/eyuBirhanu');
final _privacy = Uri.https(
  'eyubirhanu.github.io',
  '/selayu/privacy-policy.html',
);
Uri _feedback(String language, String? version) => Uri.https(
  'selayu.eyubirhanu.site',
  '/feedback.html',
  {'lang': language, 'v': ?version},
);
final _linkedin = Uri.https('www.linkedin.com', '/in/eyu-birhanu/');

Future<void> _openLink(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (error) {
    debugPrint('Could not open link: $error');
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.profileLinkUnavailable),
      content: SelectableText(uri.toString()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.close),
        ),
      ],
    ),
  );
}

Future<String?> _readVersion() async {
  try {
    final package = await PackageInfo.fromPlatform().timeout(
      const Duration(seconds: 2),
    );
    return package.version.isEmpty ? null : package.version;
  } catch (error) {
    debugPrint('Could not read Selayu version: $error');
    return null;
  }
}

Future<void> showSelayuAbout(BuildContext context) {
  final version = _readVersion();
  return showDialog<void>(
    context: context,
    builder: (context) => FutureBuilder<String?>(
      future: version,
      builder: (context, snapshot) {
        final l10n = context.l10n;
        final appVersion = snapshot.data;
        return AlertDialog(
          scrollable: true,
          icon: const Center(child: JebenaMark(size: 50)),
          title: Text(l10n.aboutTitle),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.aboutDescription),
              if (appVersion != null) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.appVersion(appVersion),
                  style: const TextStyle(color: muted),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _openLink(
                  context,
                  _feedback(
                    Localizations.localeOf(context).languageCode,
                    appVersion,
                  ),
                ),
                child: Text(l10n.sendFeedback),
              ),
              const SizedBox(height: 18),
              Text(l10n.developerCredit, style: heading(15)),
              const Text('Eyu Birhanu'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => _openLink(context, _github),
                    child: const Text('GitHub'),
                  ),
                  OutlinedButton(
                    onPressed: () => _openLink(context, _linkedin),
                    child: const Text('LinkedIn'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => _openLink(context, _privacy),
              child: Text(l10n.privacyPolicy),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    ),
  );
}
