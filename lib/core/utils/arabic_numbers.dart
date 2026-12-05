/// Converts Western digits (`0-9`) to Arabic-Indic digits (`٠-٩`),
/// matching `arNum(value)` in `reference_web/app.js`.
String arNum(Object value) {
  const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final input = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final code = input.codeUnitAt(i);
    if (code >= 48 && code <= 57) {
      buffer.write(arabicDigits[code - 48]);
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}
