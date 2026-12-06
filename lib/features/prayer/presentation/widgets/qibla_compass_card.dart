import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';

/// Qibla card with live magnetometer support (`FlutterCompass`), haptic/visual cue
/// when aligned within +-5 deg, calibration hint, and static True North fallback.
class QiblaCompassCard extends StatefulWidget {
  const QiblaCompassCard({
    super.key,
    required this.qiblaDegrees,
    required this.isLocating,
    required this.onRequestLocation,
    this.compassStream,
  });

  final double? qiblaDegrees;
  final bool isLocating;
  final VoidCallback onRequestLocation;
  final Stream<CompassEvent>? compassStream;

  @override
  State<QiblaCompassCard> createState() => _QiblaCompassCardState();
}

class _QiblaCompassCardState extends State<QiblaCompassCard> {
  StreamSubscription<CompassEvent>? _compassSub;
  double? _heading;
  double? _accuracy;
  bool _sensorAvailable = true;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _subscribeCompass();
  }

  @override
  void didUpdateWidget(covariant QiblaCompassCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.compassStream != widget.compassStream) {
      _compassSub?.cancel();
      _subscribeCompass();
    }
  }

  void _subscribeCompass() {
    try {
      final stream = widget.compassStream ?? FlutterCompass.events;
      if (stream == null) {
        _sensorAvailable = false;
        return;
      }
      _compassSub = stream.listen(
        (event) {
          if (!mounted) return;
          final h = event.heading;
          if (h == null || h.isNaN) {
            setState(() => _sensorAvailable = false);
            return;
          }
          final alignedNow = _isAligned(widget.qiblaDegrees, h);
          if (alignedNow && !_wasAligned) {
            HapticFeedback.mediumImpact();
          }
          _wasAligned = alignedNow;
          setState(() {
            _sensorAvailable = true;
            _heading = h;
            _accuracy = event.accuracy;
          });
        },
        onError: (_) {
          if (mounted) {
            setState(() => _sensorAvailable = false);
          }
        },
      );
    } catch (_) {
      _sensorAvailable = false;
    }
  }

  static bool _isAligned(double? qiblaDeg, double? headingDeg) {
    if (qiblaDeg == null || headingDeg == null) return false;
    final diff = ((qiblaDeg - headingDeg + 540) % 360) - 180;
    return diff.abs() <= 5.0;
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final qibla = widget.qiblaDegrees;
    final hasSensorHeading = _sensorAvailable && _heading != null;
    final needleDeg = hasSensorHeading
        ? ((qibla ?? 0) - _heading!)
        : (qibla ?? 0);
    final aligned = hasSensorHeading && _isAligned(qibla, _heading);
    final needsCalibration =
        hasSensorHeading && _accuracy != null && _accuracy! > 20;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: AppRadius.largeAll,
        border: Border.all(
          color: aligned ? c.success : c.line,
          width: aligned ? AppDimensions.borderFocus : AppDimensions.borderThin,
        ),
        boxShadow: AppShadows.sm(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.qiblaSectionLabel,
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.qiblaHeading,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Semantics(
              label: AppStrings.qiblaHeading,
              value: qibla != null
                  ? '${arNum(qibla.round())}° ${aligned ? AppStrings.qiblaAlignedBadge : ""}'
                  : AppStrings.qiblaDefaultResult,
              liveRegion: hasSensorHeading,
              child: SizedBox(
                width: 204,
                height: 204,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 196,
                      height: 196,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.surface,
                        border: Border.all(
                          color: aligned ? c.success : c.goldLight,
                          width: 7,
                        ),
                        boxShadow: aligned
                            ? [
                                BoxShadow(
                                  color: c.success.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                ),
                              ]
                            : AppShadows.sm(c),
                      ),
                    ),
                    // Cardinal directions (rotated with heading when live)
                    Transform.rotate(
                      angle: hasSensorHeading
                          ? (-_heading! * math.pi / 180)
                          : 0,
                      child: SizedBox(
                        width: 170,
                        height: 170,
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.topCenter,
                              child: Text(
                                AppStrings.qiblaNorthShort,
                                style: textTheme.labelLarge?.copyWith(
                                  color: c.goldDeep,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                AppStrings.qiblaSouthShort,
                                style: textTheme.labelMedium,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppStrings.qiblaEastShort,
                                style: textTheme.labelMedium,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                AppStrings.qiblaWestShort,
                                style: textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Animated Qibla needle pointing to Kaaba
                    AnimatedRotation(
                      turns: needleDeg / 360.0,
                      duration: const Duration(milliseconds: 220),
                      child: CustomPaint(
                        size: const Size(36, 132),
                        painter: _CompassNeedlePainter(
                          northColor: aligned ? c.success : c.goldDeep,
                          southColor: c.muted.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.paper,
                        border: Border.all(
                          color: aligned ? c.success : c.gold,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.mosque_rounded,
                        size: 18,
                        color: aligned ? c.success : c.goldDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (aligned)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: c.success.withValues(alpha: 0.14),
                borderRadius: AppRadius.pillAll,
                border: Border.all(color: c.success),
              ),
              child: Text(
                AppStrings.qiblaAlignedBadge,
                textAlign: TextAlign.center,
                style: textTheme.labelLarge?.copyWith(color: c.success),
              ),
            ),
          Text(
            qibla == null
                ? AppStrings.qiblaDefaultResult
                : 'اتجاه القبلة: ${arNum(qibla.toStringAsFixed(1))}° من الشمال الحقيقي.',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!hasSensorHeading)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                AppStrings.qiblaSensorUnavailable,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ),
          if (needsCalibration || !hasSensorHeading)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: AppRadius.smallAll,
                border: Border.all(color: c.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.explore_outlined, size: 18, color: c.goldDeep),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      AppStrings.qiblaCalibrationHint,
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          OutlinedButton.icon(
            onPressed: widget.isLocating ? null : widget.onRequestLocation,
            icon: widget.isLocating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
            label: const Text(AppStrings.qiblaFromMyLocationBtn),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.qiblaDegreesNote,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CompassNeedlePainter extends CustomPainter {
  const _CompassNeedlePainter({
    required this.northColor,
    required this.southColor,
  });

  final Color northColor;
  final Color southColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final northPath = Path()
      ..moveTo(cx, 4)
      ..lineTo(cx + 8, cy - 4)
      ..lineTo(cx, cy - 10)
      ..lineTo(cx - 8, cy - 4)
      ..close();

    final southPath = Path()
      ..moveTo(cx, size.height - 4)
      ..lineTo(cx + 6, cy + 4)
      ..lineTo(cx, cy + 10)
      ..lineTo(cx - 6, cy + 4)
      ..close();

    canvas.drawPath(northPath, Paint()..color = northColor);
    canvas.drawPath(southPath, Paint()..color = southColor);
  }

  @override
  bool shouldRepaint(covariant _CompassNeedlePainter oldDelegate) {
    return oldDelegate.northColor != northColor ||
        oldDelegate.southColor != southColor;
  }
}
