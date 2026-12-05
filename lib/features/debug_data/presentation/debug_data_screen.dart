import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/data/static_data_loader.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/responsive/window_size.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/theme/ward_colors.dart';
import '../../../core/theme/ward_tokens.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/section_card.dart';
import '../../quran/domain/repositories/quran_repository.dart';
import '../../quran/domain/repositories/tafsir_repository.dart';
import '../../quran/domain/repositories/timings_repository.dart';
import '../../shell/presentation/widgets/ward_app_bar.dart';
import 'cubit/debug_data_cubit.dart';

/// Temporary Task 2 debug screen for verifying repository fetch + offline cache.
// TODO(task-10): Remove temporary Task 2 debug screen.
class DebugDataScreen extends StatelessWidget {
  const DebugDataScreen({
    super.key,
    this.cubit,
  });

  final DebugDataCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider<DebugDataCubit>.value(
        value: cubit!,
        child: const _DebugDataView(),
      );
    }
    return BlocProvider<DebugDataCubit>(
      create: (_) => DebugDataCubit(
        quranRepository: getIt<QuranRepository>(),
        tafsirRepository: getIt<TafsirRepository>(),
        timingsRepository: getIt<TimingsRepository>(),
        staticDataLoader: getIt<StaticDataLoader>(),
        cacheStore: getIt<CacheStore>(),
      ),
      child: const _DebugDataView(),
    );
  }
}

class _DebugDataView extends StatelessWidget {
  const _DebugDataView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.debugDataTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
        child: PagePadding(
          child: MaxWidthContainer.reading(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.debugDataDesc,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton.icon(
                            onPressed: () =>
                                context.read<DebugDataCubit>().runChecks(),
                            icon: const Icon(Icons.cloud_download_rounded),
                            label: const Text(AppStrings.debugDataFetchAll),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await context.read<DebugDataCubit>().clearCache();
                              if (context.mounted) {
                                AppSnackBar.show(
                                  context,
                                  AppStrings.debugDataCacheCleared,
                                );
                              }
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text(AppStrings.debugDataClearCache),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                BlocBuilder<DebugDataCubit, DebugDataState>(
                  builder: (context, state) {
                    return switch (state) {
                      DebugDataInitial() => const AppEmpty(
                          title: AppStrings.debugDataTitle,
                          message: AppStrings.debugDataDesc,
                          icon: Icons.storage_rounded,
                        ),
                      DebugDataLoading() => const SectionCard(
                          child: AppLoading(),
                        ),
                      DebugDataError(:final message) => AppError(
                          message: message,
                          onRetry: () =>
                              context.read<DebugDataCubit>().runChecks(),
                        ),
                      DebugDataLoaded(:final summary) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (summary.errors.isNotEmpty) ...[
                              SectionCard(
                                borderColor: colors.error,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final err in summary.errors)
                                      Text(
                                        err,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colors.error,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                            _SummaryRowCard(
                              title: 'فهرس السور',
                              value: '${arNum(summary.surahCount)} سورة',
                              fromCache: summary.surahsFromCache,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _SummaryRowCard(
                              title: 'سورة الفاتحة',
                              value:
                                  '${summary.surahName} · ${arNum(summary.surahAyahCount)} آيات',
                              fromCache: summary.surahFromCache,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _SummaryRowCard(
                              title: 'صفحة المصحف',
                              value:
                                  'صفحة ${arNum(summary.mushafPageNumber)} · ${arNum(summary.mushafAyahCount)} آيات',
                              fromCache: summary.mushafFromCache,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _SummaryRowCard(
                              title: 'التفسير الميسر (١:١)',
                              value: summary.tafsirText,
                              fromCache: summary.tafsirFromCache,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _SummaryRowCard(
                              title: 'توقيتات الآيات (مشاري العفاسي · سورة ١)',
                              value: '${arNum(summary.timingRowsCount)} مقطع',
                              fromCache: summary.timingFromCache,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            SectionCard(
                              backgroundColor: colors.surfaceAlt,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ملفات الأصول المحلية والكاش',
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'آية اليوم: ${arNum(summary.dailyVersesCount)} · '
                                    'الأذكار: ${arNum(summary.adhkarCategoriesCount)} قسم (${arNum(summary.adhkarItemsCount)}) · '
                                    'الأدعية: ${arNum(summary.duasCount)} · '
                                    'السيرة: ${arNum(summary.seerahEventsCount)} · '
                                    'البودكاست: ${arNum(summary.podcastsCount)}',
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'الكاش الدائم: ${arNum(summary.permanentCacheCount)} · '
                                    'الكاش المؤقت: ${arNum(summary.ttlCacheCount)}',
                                    style: textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    };
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRowCard extends StatelessWidget {
  const _SummaryRowCard({
    required this.title,
    required this.value,
    required this.fromCache,
  });

  final String title;
  final String value;
  final bool fromCache;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SectionCard(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(title, style: textTheme.titleMedium),
              Chip(
                label: Text(
                  fromCache
                      ? AppStrings.debugDataFromCache
                      : AppStrings.debugDataFromNetwork,
                ),
                avatar: Icon(
                  fromCache
                      ? Icons.offline_pin_rounded
                      : Icons.cloud_done_rounded,
                  size: 16,
                  color: fromCache ? colors.success : colors.goldDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
