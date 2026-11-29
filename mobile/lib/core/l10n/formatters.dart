import 'package:intl/intl.dart';

String toDevanagariDigits(String input) {
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => String.fromCharCode(0x0966 + int.parse(m.group(0)!)),
  );
}

String toAsciiDigits(String input) {
  return input.replaceAllMapped(
    RegExp(r'[०-९]'),
    (m) => String.fromCharCode(0x30 + m.group(0)!.runes.single - 0x0966),
  );
}

String formatLocaleDigits(Object value, {required bool isMarathi}) {
  final raw = value.toString();
  return isMarathi ? toDevanagariDigits(raw) : toAsciiDigits(raw);
}

String formatIndianNumber(num value, {required bool isMarathi}) {
  final formatted = NumberFormat('#,##0', 'en_IN').format(value);
  return isMarathi ? toDevanagariDigits(formatted) : formatted;
}

String formatRupees(num amount, {required bool isMarathi}) {
  return '₹${formatIndianNumber(amount, isMarathi: isMarathi)}';
}

String formatLocalizedDate(DateTime date, {required bool isMarathi}) {
  final locale = isMarathi ? 'mr_IN' : 'en_IN';
  final formatted = DateFormat.yMMMd(locale).format(date.toLocal());
  return isMarathi ? toDevanagariDigits(formatted) : toAsciiDigits(formatted);
}
