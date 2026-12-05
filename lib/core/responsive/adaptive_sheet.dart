import 'package:flutter/material.dart';

import '../theme/ward_colors.dart';
import '../theme/ward_tokens.dart';
import 'window_size.dart';

/// Displays a modal bottom sheet on compact windows, or a centered max-560dp
/// dialog on medium and expanded windows.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final screen = ScreenInfo.of(context);
  if (screen.isCompact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: builder,
    );
  }

  return showDialog<T>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return Dialog(
        backgroundColor: colors.surface,
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.maxDialogWidth,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.largeAll,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: builder(dialogContext),
            ),
          ),
        ),
      );
    },
  );
}
