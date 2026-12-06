import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../domain/models/prayer_day.dart';

Future<PrayerCityPreset?> showPrayerCityPickerSheet(BuildContext context) {
  return showModalBottomSheet<PrayerCityPreset>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _CityPickerSheet(),
  );
}

class _CityPickerSheet extends StatefulWidget {
  const _CityPickerSheet();

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final normQuery = ArabicTextUtils.normalize(_query);
    final filtered = normQuery.isEmpty
        ? PrayerCityPreset.presets
        : PrayerCityPreset.presets.where((preset) {
            return ArabicTextUtils.normalize(preset.city).contains(normQuery) ||
                ArabicTextUtils.normalize(preset.country).contains(normQuery);
          }).toList(growable: false);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: c.paper,
            borderRadius: const BorderRadiusDirectional.vertical(
              top: Radius.circular(AppRadius.large),
            ),
          ),
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.lg,
            top: AppSpacing.md,
            bottom: AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.gold,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.prayerCityPickerTitle,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.closeLabel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: c.heading),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: AppStrings.prayerCityPickerSearch,
                  prefixIcon: Icon(Icons.search_rounded, color: c.goldDeep),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final preset = filtered[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: c.surfaceAlt,
                          child: Icon(
                            Icons.location_city_rounded,
                            color: c.goldDeep,
                          ),
                        ),
                        title: Text(
                          preset.city,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.heading,
                          ),
                        ),
                        subtitle: Text(
                          preset.country,
                          style: textTheme.bodySmall,
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: c.muted,
                        ),
                        onTap: () => Navigator.of(context).pop(preset),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
