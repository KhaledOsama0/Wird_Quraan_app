import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../data/services/prayer_device_service.dart';

Future<void> showPrayerBatteryGuidanceSheet(
  BuildContext context, {
  required DeviceBatteryStatus status,
  required VoidCallback onOpenSettings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _BatteryGuidanceSheet(
      status: status,
      onOpenSettings: onOpenSettings,
    ),
  );
}

class _BatteryGuidanceSheet extends StatelessWidget {
  const _BatteryGuidanceSheet({
    required this.status,
    required this.onOpenSettings,
  });

  final DeviceBatteryStatus status;
  final VoidCallback onOpenSettings;

  List<({String brand, String steps, bool highlighted})> _oemGuides() {
    final key = status.manufacturerKey;
    return [
      (
        brand: 'أجهزة سامسونج (One UI)',
        steps:
            'افتح الإعدادات ← التطبيقات ← وِرد ← البطارية ← اختر «غير مقيد». ومن «العناية بالجهاز ← البطارية ← حدود استخدام الخلفية» أضف وِرد إلى التطبيقات غير الموضوعة في وضع السكون.',
        highlighted: key.contains('samsung'),
      ),
      (
        brand: 'أجهزة شاومي / ريدمي / بوكو (MIUI / HyperOS)',
        steps:
            'الإعدادات ← التطبيقات ← إدارة التطبيقات ← وِرد ← فعّل «التشغيل التلقائي»، ومن «توفير البطارية» اختر «دون قيود».',
        highlighted: key.contains('xiaomi') ||
            key.contains('redmi') ||
            key.contains('poco'),
      ),
      (
        brand: 'أجهزة هواوي وهونر (EMUI / MagicOS)',
        steps:
            'الإعدادات ← البطارية ← تشغيل التطبيقات ← أوقف الإدارة التلقائية لتطبيق وِرد وفعّل السماح بالتشغيل التلقائي والعمل في الخلفية.',
        highlighted: key.contains('huawei') || key.contains('honor'),
      ),
      (
        brand: 'أجهزة أوبو / ريلمي / ون بلس (ColorOS / OxygenOS)',
        steps:
            'الإعدادات ← التطبيقات ← وِرد ← استهلاك البطارية ← فعّل «السماح بنشاط الخلفية» و«التشغيل التلقائي».',
        highlighted: key.contains('oppo') ||
            key.contains('realme') ||
            key.contains('oneplus'),
      ),
      (
        brand: 'أندرويد القياسي وأجهزة بيكسل',
        steps:
            'الإعدادات ← التطبيقات ← وِرد ← استخدام بطارية التطبيق ← اختر «غير مقيد» وتأكد من السماح بالمنبهات والتذكيرات الدقيقة.',
        highlighted: !key.contains('samsung') &&
            !key.contains('xiaomi') &&
            !key.contains('redmi') &&
            !key.contains('huawei') &&
            !key.contains('oppo'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final guides = _oemGuides();

    return Container(
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: const BorderRadiusDirectional.vertical(
          top: Radius.circular(AppRadius.large),
        ),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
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
                    AppStrings.adhanBatteryTitle,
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
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.adhanBatterySubtitle,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: status.isIgnoringBatteryOptimizations
                    ? c.success.withValues(alpha: 0.12)
                    : c.warning.withValues(alpha: 0.12),
                borderRadius: AppRadius.mediumAll,
                border: Border.all(
                  color: status.isIgnoringBatteryOptimizations
                      ? c.success
                      : c.warning,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    status.isIgnoringBatteryOptimizations
                        ? Icons.verified_rounded
                        : Icons.battery_alert_rounded,
                    color: status.isIgnoringBatteryOptimizations
                        ? c.success
                        : c.warning,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      status.isIgnoringBatteryOptimizations
                          ? AppStrings.adhanBatteryOk
                          : AppStrings.adhanBatterySubtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: c.heading,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: onOpenSettings,
              icon: const Icon(Icons.battery_saver_rounded),
              label: const Text(AppStrings.adhanBatteryAction),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final guide in guides) ...[
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: guide.highlighted ? c.surfaceAlt : c.surface,
                  borderRadius: AppRadius.mediumAll,
                  border: Border.all(
                    color: guide.highlighted ? c.gold : c.line,
                    width: guide.highlighted
                        ? AppDimensions.borderMedium
                        : AppDimensions.borderThin,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.brand,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(guide.steps, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
