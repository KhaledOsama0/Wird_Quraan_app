import 'arabic_numbers.dart';

/// Arabic text, duration, and date formatting helpers ported from `reference_web/app.js`.
abstract final class ArabicTextUtils {
  static final RegExp _alefVariants = RegExp(r'[أإآٱ]');
  static final RegExp _diacritics = RegExp(r'[\u064B-\u065F\u0670]');
  static final RegExp _arabicIndic = RegExp(r'[٠-٩]');
  static final RegExp _leadingBismillah = RegExp(
    r'^\s*بِس[ْۡ]مِ\s+[ٱا]للَّهِ\s+[ٱا]لرَّح[ْۡ]مَـ?ٰ?نِ\s+[ٱا]لرَّحِ[يی]مِ\s*',
    unicode: true,
  );

  /// Normalizes Arabic text for search, matching `normalize(value)` in `app.js`.
  static String normalize(String value) {
    final lower = value.toLowerCase();
    final step1 = lower
        .replaceAll(_alefVariants, 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ـ', '')
        .replaceAll(_diacritics, '');
    final step2 = step1.replaceAllMapped(_arabicIndic, (m) {
      const digits = '٠١٢٣٤٥٦٧٨٩';
      final idx = digits.indexOf(m.group(0)!);
      return idx == -1 ? m.group(0)! : idx.toString();
    });
    return step2.trim();
  }

  /// Strips the prepended Bismillah returned by AlQuran Cloud on Ayah 1
  /// of Surahs 2..114 (except Surah 9), matching `stripLeadingBismillah` in `app.js`.
  static String stripLeadingBismillah(
    String text,
    int surahNumber,
    int ayahNumber,
  ) {
    if (surahNumber == 1 || surahNumber == 9 || ayahNumber != 1) {
      return text;
    }
    return text.replaceFirst(_leadingBismillah, '').trim();
  }

  /// Formats seconds into `M:SS` or `H:MM:SS` with Arabic-Indic digits (`٠:٠٠`).
  static String timeText(num? seconds) {
    if (seconds == null || !seconds.isFinite || seconds < 0) {
      return '٠:٠٠';
    }
    final total = seconds.floor();
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final secs = total % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = secs.toString().padLeft(2, '0');
    return hours > 0
        ? '${arNum(hours)}:${arNum(mm)}:${arNum(ss)}'
        : '${arNum(minutes)}:${arNum(ss)}';
  }

  /// Formats audio duration or returns `'غير متاحة'` when missing/invalid (`> 8h`).
  static String durationText(num? seconds) {
    if (seconds == null ||
        !seconds.isFinite ||
        seconds <= 0 ||
        seconds > 8 * 60 * 60) {
      return 'غير متاحة';
    }
    return timeText(seconds);
  }

  /// Local `YYYY-MM-DD` date string matching `localDate()` in `app.js`.
  static String localDate([DateTime? dateTime]) {
    final d = dateTime ?? DateTime.now();
    final y = d.year.toString();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// Formats `DateTime` into `DD-MM-YYYY` expected by AlAdhan endpoints.
  static String alAdhanDate([DateTime? dateTime]) {
    final d = dateTime ?? DateTime.now();
    final day = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    final y = d.year.toString();
    return '$day-$m-$y';
  }

  /// Strips timezone suffixes like `"04:15 (EET)"` -> `"04:15"`.
  static String cleanTime(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    return value.trim().split(' ').first;
  }

  /// Formats 24-hour `HH:MM` into 12-hour Arabic format (`٤:١٥ ص`),
  /// matching `formatTime12Ar` in `app.js`.
  static String formatTime12Ar(String? hhmm) {
    final raw = cleanTime(hhmm);
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final h24 = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h24 == null || m == null) return raw;
    final period = h24 >= 12 ? 'م' : 'ص';
    final mod = h24 % 12;
    final h12 = mod == 0 ? 12 : mod;
    return '${arNum(h12)}:${arNum(m.toString().padLeft(2, '0'))} $period';
  }
}
