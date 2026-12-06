import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/tasbeeh_cubit.dart';
import '../cubit/tasbeeh_state.dart';

/// Interactive Tasbeeh counter (`#tasbeeh`) with preset phrases, custom target,
/// persistent count, haptic feedback, and a large one-handed tap target.
class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.destTasbeeh),
      body: BlocConsumer<TasbeehCubit, TasbeehState>(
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
          final cubit = context.read<TasbeehCubit>();

          return SingleChildScrollView(
            padding: context.screen.pagePadding.add(
              const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.tasbeehHeroLabel,
                      style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.tasbeehPageTitle,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.tasbeehPageSubtitle,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: AppRadius.largeAll,
                        border: Border.all(color: c.line),
                        boxShadow: AppShadows.sm(c),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final twoCols = constraints.maxWidth >= 420;
                              final dhikrField = DropdownButtonFormField<String>(
                                key: ValueKey('dhikr_${state.selectedDhikr}'),
                                initialValue: state.selectedDhikr,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: AppStrings.tasbeehChooseDhikrLabel,
                                ),
                                items: kTasbeehPresets
                                    .map(
                                      (p) => DropdownMenuItem<String>(
                                        value: p,
                                        child: Text(
                                          p,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (v) {
                                  if (v != null) cubit.selectDhikr(v);
                                },
                              );
                              final targetField = DropdownButtonFormField<int>(
                                key: ValueKey('target_${state.target}'),
                                initialValue: const [33, 99, 100, 0]
                                        .contains(state.target)
                                    ? state.target
                                    : 33,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: AppStrings.tasbeehTargetLabel,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 33,
                                    child: Text(AppStrings.tasbeehTarget33),
                                  ),
                                  DropdownMenuItem(
                                    value: 99,
                                    child: Text(AppStrings.tasbeehTarget99),
                                  ),
                                  DropdownMenuItem(
                                    value: 100,
                                    child: Text(AppStrings.tasbeehTarget100),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text(AppStrings.tasbeehTargetOpen),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) cubit.setTarget(v);
                                },
                              );

                              if (twoCols) {
                                return Row(
                                  children: [
                                    Expanded(flex: 3, child: dhikrField),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(flex: 2, child: targetField),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  dhikrField,
                                  const SizedBox(height: AppSpacing.sm),
                                  targetField,
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          Text(
                            state.selectedDhikr,
                            textAlign: TextAlign.center,
                            style: WardTypography.quranBody(
                              c,
                              fontSize: 28,
                              color: c.heading,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Large one-handed tap zone enclosing the progress ring
                          Semantics(
                            button: true,
                            liveRegion: true,
                            label: AppStrings.tasbeehTapAreaHint,
                            value:
                                '${state.selectedDhikr} · ${arNum(state.count)} · ${state.targetSubtitle}',
                            child: Material(
                              color: c.paper,
                              borderRadius: AppRadius.largeAll,
                              child: InkWell(
                                borderRadius: AppRadius.largeAll,
                                onTap: cubit.increment,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.xl,
                                    horizontal: AppSpacing.lg,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: AppRadius.largeAll,
                                    border: Border.all(
                                      color: state.justCompletedTarget
                                          ? c.gold
                                          : c.line,
                                      width: state.justCompletedTarget
                                          ? AppDimensions.borderFocus
                                          : AppDimensions.borderThin,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 180,
                                        height: 180,
                                        child: CustomPaint(
                                          painter: _TasbeehRingPainter(
                                            progress: state.ringProgress,
                                            trackColor: c.surfaceAlt,
                                            progressColor: c.gold,
                                          ),
                                          child: Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  arNum(state.count),
                                                  style: textTheme.displayMedium
                                                      ?.copyWith(
                                                    color: c.heading,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                Text(
                                                  state.targetSubtitle,
                                                  style: textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      Text(
                                        AppStrings.tasbeehTapAreaHint,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: c.goldDeep,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton(
                                onPressed: cubit.increment,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(160, 52),
                                ),
                                child: const Text(AppStrings.tasbeehTapBtn),
                              ),
                              OutlinedButton(
                                onPressed: cubit.reset,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(120, 52),
                                ),
                                child: const Text(AppStrings.tasbeehResetBtn),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.tasbeehNoteDisclaimer,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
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

class _TasbeehRingPainter extends CustomPainter {
  const _TasbeehRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;
    const strokeWidth = 10.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbeehRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
