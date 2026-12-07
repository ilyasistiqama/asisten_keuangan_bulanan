import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _number = NumberFormat.decimalPattern('id_ID');
final _short = NumberFormat('#,##0.#', 'id_ID');

/// 1250000 → "Rp1.250.000", -7534 → "-Rp7.534".
String rupiah(int n) => n < 0 ? '-Rp${_number.format(-n)}' : 'Rp${_number.format(n)}';

/// Compact form for chips: 15000 → "15rb", 1500000 → "1,5jt".
String rupiahShort(int n) {
  final a = n.abs();
  final sign = n < 0 ? '-' : '';
  if (a >= 1000000) return '$sign${_short.format(a / 1000000)}jt';
  if (a >= 1000 && a % 100 == 0) return '$sign${_short.format(a / 1000)}rb';
  return '$sign${_number.format(a)}';
}

String number(int n) => _number.format(n);

/// Parses an amount: "15.000", "15000", "15rb", "15k", "1,5jt", "1.5jt".
int? parseAmount(String s) {
  var t = s.trim().toLowerCase().replaceAll(' ', '').replaceAll('rp', '');
  if (t.isEmpty) return null;
  var factor = 1;
  if (t.endsWith('jt')) {
    factor = 1000000;
    t = t.substring(0, t.length - 2);
  } else if (t.endsWith('rb')) {
    factor = 1000;
    t = t.substring(0, t.length - 2);
  } else if (t.endsWith('k')) {
    factor = 1000;
    t = t.substring(0, t.length - 1);
  }
  if (factor == 1) return int.tryParse(t.replaceAll('.', '').replaceAll(',', ''));
  final d = double.tryParse(t.replaceAll(',', '.'));
  return d == null ? null : (d * factor).round();
}

final _date = DateFormat('EEE, d MMM yyyy', 'id_ID');
final _dateShort = DateFormat('d MMM', 'id_ID');
final _dateTime = DateFormat('d MMM yyyy HH:mm', 'id_ID');
final _monthYear = DateFormat('MMM yyyy', 'id_ID');

String formatDate(DateTime d) => _date.format(d);
String formatDateShort(DateTime d) => _dateShort.format(d);
String formatDateTime(DateTime d) => _dateTime.format(d);
String formatMonthYear(DateTime d) => _monthYear.format(d);

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Rupiah text input: digits only, thousands separators while typing.
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final n = int.tryParse(digits);
    if (n == null) return oldValue;
    final text = _number.format(n);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
