import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_numbers.dart';
import 'tasbeeh_state.dart';

/// Controller for `#tasbeeh` matching `renderTasbeeh` & `KEYS.tasbeeh`/`tasbeehTarget`.
class TasbeehCubit extends Cubit<TasbeehState> {
  TasbeehCubit({required this.prefsService})
      : super(
          TasbeehState(
            count: prefsService.getTasbeehCount(),
            target: prefsService.getTasbeehTarget(),
          ),
        );

  final PrefsService prefsService;

  void selectDhikr(String phrase) {
    emit(state.copyWith(selectedDhikr: phrase));
  }

  Future<void> setTarget(int target) async {
    await prefsService.setTasbeehTarget(target);
    emit(state.copyWith(target: target));
  }

  Future<void> increment() async {
    final nextCount = state.count + 1;
    await prefsService.setTasbeehCount(nextCount);
    final hitTarget = state.target > 0 && nextCount % state.target == 0;

    if (hitTarget) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    emit(
      state.copyWith(
        count: nextCount,
        toastMessage:
            hitTarget ? 'ما شاء الله، أتممت ${arNum(state.target)} تسبيحة!' : null,
        toastSeq: hitTarget ? state.toastSeq + 1 : state.toastSeq,
      ),
    );
  }

  Future<void> reset() async {
    await prefsService.setTasbeehCount(0);
    HapticFeedback.mediumImpact();
    emit(
      state.copyWith(
        count: 0,
        toastMessage: AppStrings.tasbeehResetToast,
        toastSeq: state.toastSeq + 1,
      ),
    );
  }
}
