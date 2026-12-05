import 'package:flutter/material.dart';

import '../theme/ward_colors.dart';
import '../theme/ward_tokens.dart';

/// Toast / snackbar helper matching `.toast` in `reference_web/style.css`.
abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final colors = context.colors;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          backgroundColor: isError ? colors.error : colors.forest,
          margin: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isError ? colors.onError : colors.appBarFg,
                ),
          ),
        ),
      );
  }
}
