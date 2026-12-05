import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/saved_ayahs_cubit.dart';

/// Saved ayahs screen (`#saved` / `renderSavedAyahs`) with open-in-reader, copy, and remove.
class SavedAyahsScreen extends StatelessWidget {
  const SavedAyahsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.savedAyahsTitle),
      body: BlocBuilder<SavedAyahsCubit, SavedAyahsState>(
        builder: (context, state) {
          if (state.ayahs.isEmpty) {
            return const AppEmpty(
              title: AppStrings.savedAyahsTitle,
              message: AppStrings.savedAyahsEmpty,
              icon: Icons.bookmarks_outlined,
            );
          }

          return ListView.separated(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.xl,
            ),
            itemCount: state.ayahs.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              if (index == 0) {
                return PagePadding(
                  child: MaxWidthContainer.reading(
                    child: Text(
                      AppStrings.savedAyahsSubtitle,
                      style: textTheme.bodySmall,
                    ),
                  ),
                );
              }
              final item = state.ayahs[index - 1];
              return PagePadding(
                child: MaxWidthContainer.reading(
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          item.text,
                          style: WardTypography.quranBody(
                            colors,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${item.surahName} · الآية ${arNum(item.ayah)}',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.goldDeep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () {
                                context.push(
                                  AppRoutes.quranReaderLocation(
                                    item.surah,
                                    ayah: item.ayah,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.chrome_reader_mode_rounded,
                                size: 18,
                              ),
                              label: const Text(AppStrings.openInReader),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        '${item.text} ﴿${arNum(item.ayah)}﴾',
                                  ),
                                );
                                if (context.mounted) {
                                  AppSnackBar.show(
                                    context,
                                    AppStrings.copiedToast,
                                  );
                                }
                              },
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              label: const Text(AppStrings.ayahActionCopy),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await context
                                    .read<SavedAyahsCubit>()
                                    .remove(item.key);
                                if (context.mounted) {
                                  AppSnackBar.show(
                                    context,
                                    AppStrings.ayahRemovedToast,
                                  );
                                }
                              },
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: colors.error,
                              ),
                              label: Text(
                                AppStrings.removeLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
