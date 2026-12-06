import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/duas_cubit.dart';
import '../cubit/duas_state.dart';

/// Comprehensive Duas library (`#duas`) with category filters, Arabic normalized search
/// (matching with and without tashkeel), external source links, copy, and share.
class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key, this.cubit});

  final DuasCubit? cubit;

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  late final DuasCubit _cubit;
  late final bool _ownsCubit;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit = widget.cubit ??
        DuasCubit(staticDataLoader: getIt<StaticDataLoader>())..init();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  Future<void> _openSource(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showSnack(AppStrings.duasLinkErrorToast);
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        final fallback = await launchUrl(uri);
        if (!fallback && mounted) _showSnack(AppStrings.duasLinkErrorToast);
      }
    } catch (_) {
      if (mounted) _showSnack(AppStrings.duasLinkErrorToast);
    }
  }

  Future<void> _copyDua(DuaItem item) async {
    await Clipboard.setData(ClipboardData(text: item.text));
    if (mounted) _showSnack(AppStrings.azkarCopyToast);
  }

  Future<void> _shareDua(DuaItem item) async {
    await SharePlus.instance.share(
      ShareParams(
        text: '${item.title}\n\n${item.text}\n\n(${AppStrings.azkarSourcePrefix}${item.source})',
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

    return BlocProvider<DuasCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: const WardAppBar(title: AppStrings.destDuas),
        body: BlocBuilder<DuasCubit, DuasState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final filterEntries = <MapEntry<String, String>>[
              const MapEntry('all', AppStrings.duasFilterAll),
              ...state.categoryLabels.entries,
            ];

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
                            AppStrings.duasHeroLabel,
                            style: textTheme.labelMedium?.copyWith(
                              color: c.goldDeep,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.duasPageTitle,
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.duasPageSubtitle,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _searchCtrl,
                            onChanged: _cubit.setQuery,
                            decoration: InputDecoration(
                              hintText: AppStrings.duasSearchHint,
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: c.goldDeep,
                              ),
                              suffixIcon: state.query.isNotEmpty
                                  ? IconButton(
                                      tooltip: AppStrings.closeLabel,
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        _cubit.setQuery('');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height: AppDimensions.minTapTarget,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: filterEntries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppSpacing.sm),
                              itemBuilder: (context, idx) {
                                final entry = filterEntries[idx];
                                return FilterChip(
                                  label: Text(entry.value),
                                  selected: state.activeCategory == entry.key,
                                  onSelected: (_) =>
                                      _cubit.selectCategory(entry.key),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: context.screen.pagePadding.add(
                    const EdgeInsetsDirectional.only(bottom: AppSpacing.xxl),
                  ),
                  sliver: SliverToBoxAdapter(
                    child: MaxWidthContainer.dashboard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.filteredItems.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              decoration: BoxDecoration(
                                color: c.paper,
                                borderRadius: AppRadius.mediumAll,
                                border: Border.all(color: c.line),
                              ),
                              child: Text(
                                AppStrings.duasEmptySearch,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium,
                              ),
                            )
                          else
                            LayoutBuilder(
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
                                    for (final item in state.filteredItems)
                                      SizedBox(
                                        width: cardWidth,
                                        child: _DuaCard(
                                          item: item,
                                          categoryLabel:
                                              state.categoryLabels[item.cat] ??
                                                  'دعاء',
                                          onOpenSource: () =>
                                              _openSource(item.url),
                                          onCopy: () => _copyDua(item),
                                          onShare: () => _shareDua(item),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            AppStrings.duasFootnote,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({
    required this.item,
    required this.categoryLabel,
    required this.onOpenSource,
    required this.onCopy,
    required this.onShare,
  });

  final DuaItem item;
  final String categoryLabel;
  final VoidCallback onOpenSource;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: AppRadius.largeAll,
        border: Border.all(color: c.line),
        boxShadow: AppShadows.sm(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(item.title, style: textTheme.titleMedium),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: AppRadius.pillAll,
                  border: Border.all(color: c.gold),
                ),
                child: Text(
                  categoryLabel,
                  style: textTheme.labelSmall?.copyWith(color: c.goldDeep),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            item.text,
            style: WardTypography.quranBody(c, fontSize: 22, color: c.heading),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              InkWell(
                borderRadius: AppRadius.smallAll,
                onTap: onOpenSource,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTapTarget,
                  ),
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
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text(AppStrings.duasCopyBtn),
                  ),
                  IconButton(
                    tooltip: AppStrings.duasShareBtn,
                    onPressed: onShare,
                    icon: Icon(Icons.share_outlined, color: c.goldDeep),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
