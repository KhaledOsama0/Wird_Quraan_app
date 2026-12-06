import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/khatma_cubit.dart';
import '../cubit/khatma_state.dart';

/// Manual Quran Khatma planner (`#khatma`) supporting 15/30/60/90 day plans,
/// quick add buttons, manual page entry, progress ring, undo, and plan reset.
class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key});

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> {
  final TextEditingController _pagesCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _pagesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitPages(KhatmaCubit cubit) async {
    final parsed = int.tryParse(_pagesCtrl.text.trim()) ?? 0;
    await cubit.addKhatmaPages(parsed);
    if (parsed > 0) {
      _pagesCtrl.text = '0';
    }
  }

  Future<void> _confirmReset(BuildContext context, KhatmaCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text(AppStrings.khatmaResetConfirmTitle),
          content: const Text(AppStrings.khatmaResetConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text(AppStrings.khatmaCancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text(AppStrings.khatmaResetConfirmAction),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await cubit.resetPlan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.destKhatma),
      body: BlocConsumer<KhatmaCubit, KhatmaState>(
        listenWhen: (prev, curr) => prev.toastSeq != curr.toastSeq,
        listener: (context, state) {
          final msg = state.toastMessage;
          if (msg != null && msg.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<KhatmaCubit>();

          return SingleChildScrollView(
            padding: context.screen.pagePadding.add(
              const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
            ),
            child: MaxWidthContainer.reading(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.khatmaHeroLabel,
                    style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.khatmaPageTitle,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.khatmaPageSubtitle,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Plan card
                  Container(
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
                        Text(
                          AppStrings.khatmaDurationPrompt,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final d in kKhatmaPlanDurations)
                              ChoiceChip(
                                label: Text('${arNum(d)} يومًا'),
                                selected: state.days == d,
                                onSelected: (_) => cubit.setPlanDays(d),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          state.dailyTargetLabel,
                          style: textTheme.titleSmall?.copyWith(
                            color: c.goldDeep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Ring + percentages
                        Center(
                          child: SizedBox(
                            width: 168,
                            height: 168,
                            child: CustomPaint(
                              painter: _KhatmaRingPainter(
                                progress: state.progressRatio,
                                trackColor: c.surfaceAlt,
                                fillColor:
                                    state.isCompleted ? c.success : c.gold,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          state.percentLabel,
                                          style:
                                              textTheme.headlineLarge?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          state.pagesLabel,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        ClipRRect(
                          borderRadius: AppRadius.pillAll,
                          child: LinearProgressIndicator(
                            value: state.progressRatio,
                            minHeight: 10,
                            backgroundColor: c.surfaceAlt,
                            color: state.isCompleted ? c.success : c.gold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Text(
                              state.remainingLabel,
                              style: textTheme.bodySmall,
                            ),
                            Text(
                              state.daysRemainingLabel,
                              style: textTheme.bodySmall?.copyWith(
                                color: state.isCompleted
                                    ? c.success
                                    : c.goldDeep,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Quick add pills verbatim from index.html
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            ActionChip(
                              label: const Text(AppStrings.khatmaQuickAdd1),
                              onPressed: () => cubit.addKhatmaPages(1),
                            ),
                            ActionChip(
                              label: const Text(AppStrings.khatmaQuickAdd5),
                              onPressed: () => cubit.addKhatmaPages(5),
                            ),
                            ActionChip(
                              label: const Text(AppStrings.khatmaQuickAdd10),
                              onPressed: () => cubit.addKhatmaPages(10),
                            ),
                            ActionChip(
                              label: const Text(AppStrings.khatmaQuickAdd20),
                              onPressed: () => cubit.addKhatmaPages(20),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        TextField(
                          controller: _pagesCtrl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submitPages(cubit),
                          decoration: const InputDecoration(
                            labelText: AppStrings.khatmaInputLabel,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilledButton(
                              onPressed: () => _submitPages(cubit),
                              child: const Text(
                                AppStrings.khatmaSaveProgressBtn,
                              ),
                            ),
                            if (state.canUndo)
                              OutlinedButton.icon(
                                onPressed: cubit.undoLastAdd,
                                icon: const Icon(Icons.undo_rounded, size: 18),
                                label: const Text(AppStrings.khatmaUndoBtn),
                              ),
                            OutlinedButton(
                              onPressed: () => _confirmReset(context, cubit),
                              child: const Text(AppStrings.khatmaResetBtn),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          state.isCompleted
                              ? AppStrings.khatmaCompletedMsg
                              : AppStrings.khatmaSavedMsg,
                          style: textTheme.bodySmall?.copyWith(
                            color: state.isCompleted ? c.success : c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KhatmaRingPainter extends CustomPainter {
  const _KhatmaRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;
    const strokeWidth = 10.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KhatmaRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}
