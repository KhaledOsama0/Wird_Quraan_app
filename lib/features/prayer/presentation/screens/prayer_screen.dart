import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../domain/models/prayer_day.dart';
import '../cubit/prayer_cubit.dart';
import '../cubit/prayer_state.dart';
import '../widgets/battery_guidance_sheet.dart';
import '../widgets/city_picker_sheet.dart';
import '../widgets/qibla_compass_card.dart';

/// Main Prayer Times, Adhan Alerts & Qibla Compass screen (`#prayer`).
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({
    super.key,
    this.compassStream,
  });

  final Stream<CompassEvent>? compassStream;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late final TextEditingController _cityCtrl;
  late final TextEditingController _countryCtrl;

  @override
  void initState() {
    super.initState();
    final st = context.read<PrayerCubit>().state;
    _cityCtrl = TextEditingController(text: st.city);
    _countryCtrl = TextEditingController(text: st.country);
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.navPrayer),
      body: BlocConsumer<PrayerCubit, PrayerState>(
        listenWhen: (prev, curr) =>
            prev.toastSeq != curr.toastSeq ||
            prev.city != curr.city ||
            prev.country != curr.country,
        listener: (context, state) {
          if (_cityCtrl.text != state.city && !state.isUsingGps) {
            _cityCtrl.text = state.city;
          }
          if (_countryCtrl.text != state.country && !state.isUsingGps) {
            _countryCtrl.text = state.country;
          }
          final msg = state.toastMessage;
          if (msg != null && msg.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        builder: (context, state) {
          final isWide = !context.screen.isCompact;

          return SingleChildScrollView(
            padding: context.screen.pagePadding.add(
              const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.maxDashboardWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.prayerHeroLabel,
                      style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.prayerPageTitle,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.prayerPageSubtitle,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _PrayerTimesPanel(
                              state: state,
                              cityCtrl: _cityCtrl,
                              countryCtrl: _countryCtrl,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            flex: 3,
                            child: QiblaCompassCard(
                              qiblaDegrees: state.qiblaDegrees,
                              isLocating: state.isLocating,
                              compassStream: widget.compassStream,
                              onRequestLocation: () => context
                                  .read<PrayerCubit>()
                                  .useCurrentLocation(),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PrayerTimesPanel(
                            state: state,
                            cityCtrl: _cityCtrl,
                            countryCtrl: _countryCtrl,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          QiblaCompassCard(
                            qiblaDegrees: state.qiblaDegrees,
                            isLocating: state.isLocating,
                            compassStream: widget.compassStream,
                            onRequestLocation: () => context
                                .read<PrayerCubit>()
                                .useCurrentLocation(),
                          ),
                        ],
                      ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PrayerTimesPanel extends StatelessWidget {
  const _PrayerTimesPanel({
    required this.state,
    required this.cityCtrl,
    required this.countryCtrl,
  });

  final PrayerState state;
  final TextEditingController cityCtrl;
  final TextEditingController countryCtrl;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<PrayerCubit>();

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
          // Top header: Location + Hijri Date
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.prayerTodayLabel,
                    style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                  ),
                  Text(
                    state.locationLabel.isEmpty
                        ? AppStrings.prayerChooseCityHeading
                        : state.locationLabel,
                    style: textTheme.headlineMedium,
                  ),
                ],
              ),
              Text(
                state.dateHeaderText,
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Next prayer countdown banner
          if (state.nextPrayerKey != null)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.forest, c.forest2],
                ),
                borderRadius: AppRadius.mediumAll,
                border: Border.all(color: c.gold),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.notifications_active_rounded,
                        color: c.goldLight,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            style: textTheme.bodyMedium?.copyWith(
                              color: c.appBarFg,
                            ),
                            children: [
                              const TextSpan(
                                text: '${AppStrings.prayerNextLabel} ',
                              ),
                              TextSpan(
                                text: arabicPrayerName(state.nextPrayerKey!),
                                style: textTheme.titleMedium?.copyWith(
                                  color: c.goldLight,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: c.gold,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      state.countdownText,
                      style: textTheme.labelLarge?.copyWith(
                        color: c.forest,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // City & Country controls + preset picker + GPS trigger
          _LocationControlsSection(
            state: state,
            cityCtrl: cityCtrl,
            countryCtrl: countryCtrl,
            cubit: cubit,
          ),
          const SizedBox(height: AppSpacing.md),

          // Prayer cards grid (Fajr..Isha)
          if (state.isLoading && state.today == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.today != null)
            _PrayerCardsGrid(state: state)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                state.errorMessage ?? AppStrings.prayerChooseCityHeading,
                style: textTheme.bodySmall,
              ),
            ),

          const SizedBox(height: AppSpacing.lg),

          // Adhan & Notification configuration box
          _AdhanNotificationBox(state: state),

          if (state.statusMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(state.statusMessage!, style: textTheme.bodySmall),
          ],
          if (state.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              state.errorMessage!,
              style: textTheme.bodySmall?.copyWith(color: c.error),
            ),
            if (state.canOpenAppSettingsForLocation)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: cubit.openLocationSettings,
                  icon: const Icon(Icons.settings_rounded),
                  label: const Text(AppStrings.prayerOpenAppSettings),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.prayerAlAdhanDisclaimer,
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _LocationControlsSection extends StatelessWidget {
  const _LocationControlsSection({
    required this.state,
    required this.cityCtrl,
    required this.countryCtrl,
    required this.cubit,
  });

  final PrayerState state;
  final TextEditingController cityCtrl;
  final TextEditingController countryCtrl;
  final PrayerCubit cubit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 460;
            final cityField = TextField(
              controller: cityCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: AppStrings.prayerCityHint,
              ),
            );
            final countryField = TextField(
              controller: countryCtrl,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => cubit.loadByCity(
                cityCtrl.text,
                countryCtrl.text,
              ),
              decoration: const InputDecoration(
                labelText: AppStrings.prayerCountryHint,
              ),
            );

            if (twoCol) {
              return Row(
                children: [
                  Expanded(child: cityField),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: countryField),
                ],
              );
            }
            return Column(
              children: [
                cityField,
                const SizedBox(height: AppSpacing.sm),
                countryField,
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<int>(
          key: ValueKey('method_${state.methodId}'),
          initialValue: CalculationMethodOption.all.any((m) => m.id == state.methodId)
              ? state.methodId
              : CalculationMethodOption.defaultMethodId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: AppStrings.prayerCalculationMethodLabel,
          ),
          items: CalculationMethodOption.all
              .map(
                (m) => DropdownMenuItem<int>(
                  value: m.id,
                  child: Text(m.nameAr, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) cubit.setCalculationMethod(value);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<int>(
          key: ValueKey('madhab_${state.asrMadhab}'),
          initialValue: state.asrMadhab,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: AppStrings.prayerMadhabLabel,
          ),
          items: const [
            DropdownMenuItem<int>(
              value: 0,
              child: Text(
                AppStrings.prayerMadhabShafi,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            DropdownMenuItem<int>(
              value: 1,
              child: Text(
                AppStrings.prayerMadhabHanafi,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          onChanged: (value) {
            if (value != null) cubit.setAsrMadhab(value);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton(
              onPressed: () => cubit.loadByCity(cityCtrl.text, countryCtrl.text),
              child: const Text(AppStrings.prayerShowTimes),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showPrayerCityPickerSheet(context);
                if (picked != null && context.mounted) {
                  cityCtrl.text = picked.city;
                  countryCtrl.text = picked.country;
                  await cubit.loadByCity(
                    picked.city,
                    picked.country,
                    presetLatitude: picked.latitude,
                    presetLongitude: picked.longitude,
                  );
                }
              },
              icon: const Icon(Icons.location_city_rounded),
              label: const Text(AppStrings.prayerChooseFromList),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: state.isLocating ? null : cubit.useCurrentLocation,
            icon: state.isLocating
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.goldDeep,
                    ),
                  )
                : Icon(Icons.my_location_rounded, color: c.goldDeep),
            label: Text(
              AppStrings.prayerUseCurrentLocation,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: c.goldDeep,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrayerCardsGrid extends StatelessWidget {
  const _PrayerCardsGrid({required this.state});

  final PrayerState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<PrayerCubit>();
    final day = state.today!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 520 ? 3 : 2;
        final spacing = AppSpacing.sm;
        final tileWidth = (constraints.maxWidth - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final key in prayerDisplayOrder)
              SizedBox(
                width: tileWidth,
                child: _PrayerTile(
                  prayerKey: key,
                  timeFormatted: ArabicTextUtils.formatTime12Ar(
                    day.timeFor(key),
                  ),
                  isNext: state.nextPrayerKey == key,
                  isAlertEligible: prayerAlertOrder.contains(key),
                  alertEnabled: state.perPrayerEnabled[key] ?? true,
                  onToggleAlert: () => cubit.togglePrayerAlert(
                    key,
                    !(state.perPrayerEnabled[key] ?? true),
                  ),
                  colors: c,
                  textTheme: textTheme,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.prayerKey,
    required this.timeFormatted,
    required this.isNext,
    required this.isAlertEligible,
    required this.alertEnabled,
    required this.onToggleAlert,
    required this.colors,
    required this.textTheme,
  });

  final String prayerKey;
  final String timeFormatted;
  final bool isNext;
  final bool isAlertEligible;
  final bool alertEnabled;
  final VoidCallback onToggleAlert;
  final WardColors colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(
          color: isNext ? colors.gold : colors.line,
          width: isNext ? AppDimensions.borderFocus : AppDimensions.borderThin,
        ),
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: colors.gold.withValues(alpha: 0.2),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  arabicPrayerName(prayerKey),
                  style: textTheme.bodySmall?.copyWith(
                    color: isNext ? colors.goldDeep : colors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isAlertEligible)
                InkWell(
                  borderRadius: AppRadius.pillAll,
                  onTap: onToggleAlert,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Icon(
                      alertEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      size: 18,
                      color: alertEnabled ? colors.goldDeep : colors.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            timeFormatted,
            style: textTheme.headlineSmall?.copyWith(
              color: colors.heading,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdhanNotificationBox extends StatelessWidget {
  const _AdhanNotificationBox({required this.state});

  final PrayerState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<PrayerCubit>();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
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
              Text(
                AppStrings.adhanSectionTitle,
                style: textTheme.titleMedium,
              ),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  OutlinedButton.icon(
                    onPressed: state.isPlayingAdhanTest
                        ? cubit.stopTestAdhan
                        : cubit.playTestAdhan,
                    icon: Icon(
                      state.isPlayingAdhanTest
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      size: 18,
                    ),
                    label: Text(
                      state.isPlayingAdhanTest
                          ? AppStrings.adhanStopBtn
                          : AppStrings.adhanTestBtn,
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.adhanTestNotificationBtn,
                    onPressed: cubit.sendTestNotification,
                    icon: Icon(
                      Icons.notification_add_outlined,
                      color: c.goldDeep,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),

          // Permission warning cards (Android 13+ notification or Android 12+ exact alarm)
          if (!state.permissions.notificationsGranted)
            _PermissionWarningBanner(
              title: AppStrings.adhanNotificationPermTitle,
              body: AppStrings.adhanNotificationPermBody,
              buttonLabel: AppStrings.adhanNotificationPermBtn,
              onPressed: cubit.requestNotificationPermissionExplicit,
            ),
          if ((state.notifyEnabled || state.adhanSoundEnabled) &&
              !state.permissions.exactAlarmsGranted)
            _PermissionWarningBanner(
              title: AppStrings.adhanExactAlarmTitle,
              body: AppStrings.adhanExactAlarmBody,
              buttonLabel: AppStrings.adhanExactAlarmBtn,
              onPressed: cubit.requestExactAlarmPermission,
            ),

          _AdhanSwitchRow(
            label: AppStrings.adhanNotifyToggle,
            value: state.notifyEnabled,
            onChanged: cubit.setNotifyEnabled,
            textTheme: textTheme,
          ),
          _AdhanSwitchRow(
            label: AppStrings.adhanSoundToggle,
            value: state.adhanSoundEnabled,
            onChanged: cubit.setAdhanSoundEnabled,
            textTheme: textTheme,
          ),
          const SizedBox(height: AppSpacing.sm),

          LayoutBuilder(
            builder: (context, constraints) {
              final twoCol = constraints.maxWidth >= 460;
              final leadField = DropdownButtonFormField<int>(
                key: ValueKey('lead_${state.leadMinutes}'),
                initialValue: const [0, 5, 10, 15].contains(state.leadMinutes)
                    ? state.leadMinutes
                    : 5,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: AppStrings.adhanLeadLabel,
                ),
                items: const [
                  DropdownMenuItem(value: 5, child: Text(AppStrings.adhanLead5)),
                  DropdownMenuItem(value: 10, child: Text(AppStrings.adhanLead10)),
                  DropdownMenuItem(value: 15, child: Text(AppStrings.adhanLead15)),
                  DropdownMenuItem(value: 0, child: Text(AppStrings.adhanLead0)),
                ],
                onChanged: (v) {
                  if (v != null) cubit.setLeadMinutes(v);
                },
              );
              final voiceField = DropdownButtonFormField<String>(
                key: ValueKey('voice_${state.adhanVoiceId}'),
                initialValue: AdhanVoice.byId(state.adhanVoiceId).id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: AppStrings.adhanVoiceLabel,
                ),
                items: AdhanVoice.allAlertVoices
                    .map(
                      (v) => DropdownMenuItem<String>(
                        value: v.id,
                        child: Text(v.label, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (v) {
                  if (v != null) cubit.setAdhanVoice(v);
                },
              );

              if (twoCol) {
                return Row(
                  children: [
                    Expanded(child: leadField),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: voiceField),
                  ],
                );
              }
              return Column(
                children: [
                  leadField,
                  const SizedBox(height: AppSpacing.sm),
                  voiceField,
                ],
              );
            },
          ),

          const SizedBox(height: AppSpacing.sm),
          if (state.scheduledNotificationCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                'التنبيهات المجدولة للـ ٧ أيام القادمة: ${arNum(state.scheduledNotificationCount)} تنبيهًا.',
                style: textTheme.bodySmall?.copyWith(
                  color: c.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Text(
            AppStrings.adhanBackgroundNote,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () {
                showPrayerBatteryGuidanceSheet(
                  context,
                  status: state.batteryStatus,
                  onOpenSettings: cubit.openBatteryOptimizationSettings,
                );
              },
              icon: Icon(
                state.batteryStatus.isIgnoringBatteryOptimizations
                    ? Icons.verified_user_outlined
                    : Icons.battery_alert_rounded,
                size: 18,
              ),
              label: const Text(AppStrings.adhanBatteryGuideBtn),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdhanSwitchRow extends StatelessWidget {
  const _AdhanSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.textTheme,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.smallAll,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(child: Text(label, style: textTheme.bodyMedium)),
            const SizedBox(width: AppSpacing.sm),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionWarningBanner extends StatelessWidget {
  const _PermissionWarningBanner({
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.14),
        borderRadius: AppRadius.smallAll,
        border: Border.all(color: c.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(color: c.heading),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: onPressed,
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}
