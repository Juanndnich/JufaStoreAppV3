import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _idDecimal = NumberFormat.decimalPattern('id_ID');

  static String rupiah(num value, {bool showPlus = false}) {
    final rounded = value.round();
    final absFormatted = _idDecimal.format(rounded.abs());
    if (rounded < 0) return '-Rp $absFormatted';
    if (showPlus && rounded > 0) return '+Rp $absFormatted';
    return 'Rp $absFormatted';
  }

  static String robux(int value, {bool showMinus = false}) {
    final absFormatted = _idDecimal.format(value.abs());
    if (showMinus && value > 0) return '-$absFormatted R\$';
    if (value < 0) return '-$absFormatted R\$';
    return '$absFormatted R\$';
  }

  static String number(num value) => _idDecimal.format(value.round());

  static int parseInt(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  static double parseDouble(String raw) {
    final normalized = raw.replaceAll('.', '').replaceAll(',', '.');
    final cleaned = normalized.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }
}
