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
    final cleaned = raw.trim().replaceAll(RegExp(r'[^0-9.,]'), '');
    if (cleaned.isEmpty) return 0;

    final hasDot = cleaned.contains('.');
    final hasComma = cleaned.contains(',');

    String normalized;
    if (hasDot && hasComma) {
      // e.g. "1.500,50" -> "1500.50", or "1,500.50" -> "1500.50"
      if (cleaned.lastIndexOf(',') > cleaned.lastIndexOf('.')) {
        normalized = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = cleaned.replaceAll(',', '');
      }
    } else if (hasComma) {
      final parts = cleaned.split(',');
      if (parts.length == 2 && parts[1].length != 3) {
        normalized = '${parts[0]}.${parts[1]}';
      } else if (parts.length == 2 && parts[0] == '0') {
        normalized = '${parts[0]}.${parts[1]}';
      } else {
        normalized = cleaned.replaceAll(',', '.');
      }
    } else if (hasDot) {
      final parts = cleaned.split('.');
      if (parts.length > 2) {
        // Multiple dots -> thousand separators like "1.500.000"
        normalized = cleaned.replaceAll('.', '');
      } else if (parts[1].length == 3 && parts[0] != '0' && parts[0].isNotEmpty) {
        // Single dot with 3 trailing digits & non-zero prefix (e.g. "1.500")
        normalized = cleaned.replaceAll('.', '');
      } else {
        // Decimal dot from Android numeric keyboard (e.g. "145.5", "10.25", "0.125")
        normalized = cleaned;
      }
    } else {
      normalized = cleaned;
    }

    return double.tryParse(normalized) ?? 0;
  }

  static String rateNumber(double rate) {
    if (rate % 1 == 0) return rate.toInt().toString();
    return rate.toString();
  }
}
