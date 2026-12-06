import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';

/// Dedicated in-app Privacy Policy & Attributed Sources screen
/// adapted from `reference_web/privacy.html`.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key, this.urlLauncher});

  final Future<bool> Function(Uri url)? urlLauncher;

  static const List<({String label, String url})> _sources = [
    (label: 'AlQuran Cloud API', url: 'https://alquran.cloud/api'),
    (label: 'MP3Quran API', url: 'https://www.mp3quran.net/ar/api'),
    (label: 'AlAdhan API', url: 'https://aladhan.com/prayer-times-api'),
    (label: 'Sunnah.com', url: 'https://sunnah.com'),
    (label: 'Quran.com', url: 'https://quran.com'),
  ];

  Future<void> _openSource(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      if (urlLauncher != null) {
        final ok = await urlLauncher!(uri);
        if (!ok && context.mounted) {
          AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
        }
        return;
      }
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        final fallback = await launchUrl(uri);
        if (!fallback && context.mounted) {
          AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
        }
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.privacyScreenTitle),
      body: SingleChildScrollView(
        padding: context.screen.pagePadding.add(
          const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
        ),
        child: MaxWidthContainer.reading(
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.privacyBadgeLabel,
                  style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.privacyScreenTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.privacyUpdatedLabel,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Divider(color: c.line, height: 1),
                const SizedBox(height: AppSpacing.lg),
                _PolicySection(
                  title: AppStrings.privacyNoDataHeading,
                  body: AppStrings.privacyNoDataBody,
                ),
                _PolicySection(
                  title: AppStrings.privacyLocationHeading,
                  body: AppStrings.privacyLocationBody,
                ),
                _PolicySection(
                  title: AppStrings.privacyNotificationHeading,
                  body: AppStrings.privacyNotificationBody,
                ),
                _PolicySection(
                  title: AppStrings.privacyAudioHeading,
                  body: AppStrings.privacyAudioBody,
                ),
                Text(
                  AppStrings.privacySourcesHeading,
                  style: textTheme.titleMedium?.copyWith(color: c.heading),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final source in _sources)
                      ActionChip(
                        avatar: Icon(
                          Icons.open_in_new_rounded,
                          size: 16,
                          color: c.goldDeep,
                        ),
                        label: Text(source.label),
                        onPressed: () => _openSource(context, source.url),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _PolicySection(
                  title: AppStrings.privacyCacheHeading,
                  body: AppStrings.privacyCacheBody,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({
    required this.title,
    required this.body,
    this.isLast = false,
  });

  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: isLast ? 0 : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(color: c.heading),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            style: textTheme.bodyMedium?.copyWith(
              color: c.ink,
              height: 1.85,
            ),
          ),
        ],
      ),
    );
  }
}
