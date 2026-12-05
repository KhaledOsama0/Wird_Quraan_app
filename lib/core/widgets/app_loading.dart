import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/ward_colors.dart';
import '../theme/ward_tokens.dart';

/// Standardized loading indicator adhering to Ward tokens.
class AppLoading extends StatelessWidget {
  const AppLoading({
    super.key,
    this.message = AppStrings.loading,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colors.goldDeep,
                backgroundColor: colors.surfaceAlt,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
