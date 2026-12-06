import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../domain/models/azkar_category.dart';
import '../cubit/azkar_cubit.dart';
import '../cubit/azkar_state.dart';

/// Daily Azkar screen (`#azkar`) with category tabs, progress bar, verbatim notes,
/// verified `url_launcher` source links, haptic feedback, and automatic daily reset.
class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  Future<void> _openSourceUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showSnack(AppStrings.duasLinkErrorToast);
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final fallback = await launchUrl(uri);
        if (!fallback && mounted) {
          _showSnack(AppStrings.duasLinkErrorToast);
        }
      }
    } catch (_) {
      if (mounted) {
        _showSnack(AppStrings.duasLinkErrorToast);
      }
    }
  }

  Future<void> _copyDhikr(DhikrItem item) async {
    await Clipboard.setData(ClipboardData(text: item.displayText));
    if (mounted) {
      _showSnack(AppStrings.azkarCopyToast);
    }
  }

  Future<void> _shareDhikr(DhikrItem item) async {
    await SharePlus.instance.share(
      ShareParams(
        text: '${item.displayText}\n\n(${AppStrings.azkarSourcePrefix}${item.source})',
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.navAzkar),
      body: BlocConsumer<AzkarCubit, AzkarState>(
        listenWhen: (prev, curr) => prev.toastSeq != curr.toastSeq,
        listener: (context, state) {
          final msg = state.toastMessage;
          if (msg != null && msg.isNotEmpty) {
            _showSnack(msg);
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final cubit = context.read<AzkarCubit>();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: context.screen.pagePadding.add(
                    const EdgeInsetsDirectional.only(
                      top: AppSpacing.lg,
                      bottom: AppSpacing.md,
                    ),
                  ),
                  child: MaxWidthContainer.dashboard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppStrings.azkarHeroLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: c.goldDeep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.azkarPageTitle,
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.azkarPageSubtitle,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Category tabs
                        SizedBox(
                          height: AppDimensions.minTapTarget,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: AzkarCategoryMeta.all.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.sm),
                            itemBuilder: (context, idx) {
                              final meta = AzkarCategoryMeta.all[idx];
                              final selected = meta.key == state.activeCategory;
                              return ChoiceChip(
                                label: Text(meta.label),
                                selected: selected,
                                onSelected: (_) => cubit.selectCategory(meta.key),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Progress toolbar
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: c.paper,
                            borderRadius: AppRadius.mediumAll,
                            border: Border.all(color: c.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.activeCountLabel,
                                        style: textTheme.bodySmall,
                                      ),
                                      Text(
                                        state.activeProgressLabel,
                                        style: textTheme.titleSmall?.copyWith(
                                          color: c.goldDeep,
                                        ),
                                      ),
                                    ],
                                  ),
                                  OutlinedButton(
                                    onPressed: cubit.resetActiveCategory,
                                    child: const Text(
                                      AppStrings.azkarResetCategoryBtn,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ClipRRect(
                                borderRadius: AppRadius.pillAll,
                                child: LinearProgressIndicator(
                                  value: state.activeProgressRatio,
                                  minHeight: 8,
                                  backgroundColor: c.surfaceAlt,
                                  color: c.gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Azkar cards list / 2-column grid on wider viewports
              SliverPadding(
                padding: context.screen.pagePadding.add(
                  const EdgeInsetsDirectional.only(bottom: AppSpacing.xxl),
                ),
                sliver: SliverToBoxAdapter(
                  child: MaxWidthContainer.dashboard(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final twoCols = constraints.maxWidth >= 680;
                        final spacing = AppSpacing.md;
                        final cardWidth = twoCols
                            ? (constraints.maxWidth - spacing) / 2
                            : constraints.maxWidth;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final item in state.activeItems)
                              SizedBox(
                                width: cardWidth,
                                child: _DhikrCard(
                                  item: item,
                                  currentCount: state.countFor(item.id),
                                  onIncrement: () => cubit.incrementDhikr(item),
                                  onCompleteAll: () =>
                                      cubit.completeDhikr(item),
                                  onOpenSource: () => _openSourceUrl(item.url),
                                  onCopy: () => _copyDhikr(item),
                                  onShare: () => _shareDhikr(item),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.item,
    required this.currentCount,
    required this.onIncrement,
    required this.onCompleteAll,
    required this.onOpenSource,
    required this.onCopy,
    required this.onShare,
  });

  final DhikrItem item;
  final int currentCount;
  final VoidCallback onIncrement;
  final VoidCallback onCompleteAll;
  final VoidCallback onOpenSource;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final clampedDone = currentCount.clamp(0, item.count);
    final remaining = (item.count - clampedDone).clamp(0, item.count);
    final isDone = clampedDone >= item.count;

    return AnimatedOpacity(
      opacity: isDone ? 0.78 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: isDone ? c.surfaceAlt : c.paper,
        borderRadius: AppRadius.largeAll,
        child: InkWell(
          borderRadius: AppRadius.largeAll,
          onTap: isDone ? null : onIncrement,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: AppRadius.largeAll,
              border: Border.all(
                color: isDone ? c.gold : c.line,
                width: isDone
                    ? AppDimensions.borderMedium
                    : AppDimensions.borderThin,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.displayText,
                  style: WardTypography.quranBody(
                    c,
                    fontSize: 22,
                    color: c.heading,
                  ),
                ),
                if (item.note != null && item.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: AppRadius.smallAll,
                      border: Border.all(color: c.line),
                    ),
                    child: Text(
                      item.note!,
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    // Meta: clickable external source link + copy + share
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Semantics(
                          label: AppStrings.azkarOpenSourceSemantic,
                          button: true,
                          child: InkWell(
                            borderRadius: AppRadius.smallAll,
                            onTap: onOpenSource,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 14,
                                    color: c.goldDeep,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      '${AppStrings.azkarSourcePrefix}${item.source}',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: c.goldDeep,
                                        decoration: TextDecoration.underline,
                                        decorationColor: c.goldDeep,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.duasCopyBtn,
                          onPressed: onCopy,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: c.muted,
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.duasShareBtn,
                          onPressed: onShare,
                          icon: Icon(
                            Icons.share_outlined,
                            size: 18,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),

                    // Counter + optional Complete All + Tap circle
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (!isDone && item.count > 3)
                          OutlinedButton(
                            onPressed: onCompleteAll,
                            child: const Text(AppStrings.azkarCompleteAllBtn),
                          ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              isDone
                                  ? 'مكتمل ✓'
                                  : 'متبقٍ: ${arNum(remaining)}',
                              style: textTheme.labelSmall?.copyWith(
                                color: isDone ? c.success : c.goldDeep,
                              ),
                            ),
                            Text(
                              '${arNum(clampedDone)} / ${arNum(item.count)}',
                              style: textTheme.labelLarge,
                            ),
                          ],
                        ),
                        Semantics(
                          label: 'تسجيل تكرار الذكر ${item.text}',
                          button: true,
                          child: InkWell(
                            borderRadius: AppRadius.pillAll,
                            onTap: isDone ? null : onIncrement,
                            child: Container(
                              width: AppDimensions.minTapTarget,
                              height: AppDimensions.minTapTarget,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone ? c.gold : c.forest,
                                border: Border.all(color: c.gold),
                              ),
                              child: Icon(
                                isDone ? Icons.check_rounded : Icons.add_rounded,
                                color: isDone ? c.forest : c.appBarFg,
                              ),
                            ),
                          ),
                        ),
                      ],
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
