import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';

/// Contextual ayah action bar shown when an ayah is selected in the reader.
class AyahActionBar extends StatelessWidget {
  const AyahActionBar({
    super.key,
    required this.surahName,
    required this.ayahNumber,
    required this.isSaved,
    required this.onTafsir,
    required this.onToggleSave,
    required this.onCopy,
    required this.onShare,
    required this.onBookmark,
    this.onPlayFromHere,
    required this.onClose,
  });

  final String surahName;
  final int ayahNumber;
  final bool isSaved;
  final VoidCallback onTafsir;
  final VoidCallback onToggleSave;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback? onPlayFromHere;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: colors.goldDeep,
              width: AppDimensions.borderMedium,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$surahName · الآية ${arNum(ayahNumber)}',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.goldDeep,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.closeLabel,
                      onPressed: onClose,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: onTafsir,
                      icon: const Icon(Icons.auto_stories_rounded, size: 18),
                      label: const Text(AppStrings.ayahActionTafsir),
                    ),
                    OutlinedButton.icon(
                      onPressed: onToggleSave,
                      icon: Icon(
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isSaved
                            ? AppStrings.ayahActionSaved
                            : AppStrings.ayahActionSave,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: onCopy,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text(AppStrings.ayahActionCopy),
                    ),
                    OutlinedButton.icon(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text(AppStrings.ayahActionShare),
                    ),
                    OutlinedButton.icon(
                      onPressed: onBookmark,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text(AppStrings.ayahActionBookmark),
                    ),
                    if (onPlayFromHere != null)
                      OutlinedButton.icon(
                        onPressed: onPlayFromHere,
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text(AppStrings.playerPlayFromHere),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
