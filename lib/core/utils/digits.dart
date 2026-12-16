/// Converts Arabic-Indic (٠-٩) and Persian (۰-۹) digits to 0-9. Arabic
/// keyboards type them; apply it before validating or sending numbers.
String toLatinDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= _arabicZero && rune <= _arabicZero + 9) {
      buffer.writeCharCode(_latinZero + rune - _arabicZero);
    } else if (rune >= _persianZero && rune <= _persianZero + 9) {
      buffer.writeCharCode(_latinZero + rune - _persianZero);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

const int _latinZero = 0x30;
const int _arabicZero = 0x0660;
const int _persianZero = 0x06F0;
