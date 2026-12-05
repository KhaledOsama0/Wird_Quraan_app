import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/adaptive_sheet.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/repositories/tafsir_repository.dart';
import '../cubit/tafsir_cubit.dart';

/// Opens an adaptive bottom sheet / dialog showing `ar.muyassar` tafsir for an ayah.
Future<void> showTafsirSheet(
  BuildContext context, {
  required int surahNumber,
  required int ayahNumber,
  required String surahName,
}) {
  return showAdaptiveSheet<void>(
    context: context,
    builder: (sheetContext) {
      return BlocProvider<TafsirCubit>(
        create: (_) => TafsirCubit(
          tafsirRepository: getIt<TafsirRepository>(),
        )..load(surahNumber, ayahNumber),
        child: _TafsirSheetBody(
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
          surahName: surahName,
        ),
      );
    },
  );
}

class _TafsirSheetBody extends StatelessWidget {
  const _TafsirSheetBody({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'تفسير $surahName · الآية ${arNum(ayahNumber)}',
                  style: textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: AppStrings.closeLabel,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          BlocBuilder<TafsirCubit, TafsirState>(
            builder: (context, state) {
              return switch (state) {
                TafsirLoading() =>
                  const AppLoading(message: AppStrings.loadingTafsir),
                TafsirError(:final message) => AppError(
                    message: message,
                    onRetry: () => context
                        .read<TafsirCubit>()
                        .load(surahNumber, ayahNumber),
                  ),
                TafsirLoaded(:final entry) => Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            entry.text,
                            style: textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Divider(color: colors.line),
                          Text(
                            AppStrings.tafsirSourceNote,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              };
            },
          ),
        ],
      ),
    );
  }
}
