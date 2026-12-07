import 'package:url_launcher/url_launcher.dart';

class DurationParser {
  const DurationParser._();

  /// Parses duration strings like "1 Bulan", "30 Hari", "2 Minggu", "1 Tahun",
  /// "3 bln", "7d", "1y" into a [Duration] for estimating subscription expiry.
  /// Returns null if the duration cannot be recognized.
  static Duration? parseToDuration(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    final match = RegExp(
      r'(\d+)\s*(hari|hr|day|days|d|minggu|mgg|week|weeks|w|bulan|bln|month|months|mo|m|tahun|thn|year|years|yr|y)\b',
    ).firstMatch(normalized);

    if (match == null) return null;
    final count = int.tryParse(match.group(1) ?? '');
    final unit = match.group(2) ?? '';
    if (count == null || count <= 0) return null;

    if (unit == 'hari' ||
        unit == 'hr' ||
        unit == 'day' ||
        unit == 'days' ||
        unit == 'd') {
      return Duration(days: count);
    }
    if (unit == 'minggu' ||
        unit == 'mgg' ||
        unit == 'week' ||
        unit == 'weeks' ||
        unit == 'w') {
      return Duration(days: count * 7);
    }
    if (unit == 'bulan' ||
        unit == 'bln' ||
        unit == 'month' ||
        unit == 'months' ||
        unit == 'mo' ||
        unit == 'm') {
      return Duration(days: count * 30);
    }
    if (unit == 'tahun' ||
        unit == 'thn' ||
        unit == 'year' ||
        unit == 'years' ||
        unit == 'yr' ||
        unit == 'y') {
      return Duration(days: count * 365);
    }
    return null;
  }

  static DateTime? computeExpiryDate(DateTime startDate, String durationLabel) {
    final dur = parseToDuration(durationLabel);
    if (dur == null) return null;
    final base = DateTime(startDate.year, startDate.month, startDate.day);
    return base.add(dur);
  }

  /// Normalizes Indonesian WhatsApp numbers (08xx -> 628xx, strips spaces/dashes).
  static String normalizeWhatsappNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('8')) {
      return '62$digits';
    }
    return digits;
  }

  static Future<bool> openWhatsappChat({
    required String phone,
    required String message,
  }) async {
    final normalized = normalizeWhatsappNumber(phone);
    if (normalized.isEmpty) return false;
    final uri = Uri.parse(
      'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
