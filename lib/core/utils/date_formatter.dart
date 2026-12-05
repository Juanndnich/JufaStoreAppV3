class DateFormatter {
  const DateFormatter._();

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String shortDate(DateTime dt) {
    return '${dt.day} ${_shortMonths[dt.month - 1]} ${dt.year}';
  }

  static String shortDayMonth(DateTime dt) {
    return '${dt.day} ${_shortMonths[dt.month - 1]}';
  }

  static String monthYear(DateTime dt) {
    return '${_fullMonths[dt.month - 1]} ${dt.year}';
  }

  static String dateTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${shortDate(dt)}, $hh:$mm';
  }

  static String relativeDue(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diff = due.difference(today).inDays;
    if (diff < 0) return 'Terlambat ${diff.abs()} hari';
    if (diff == 0) return 'Jatuh tempo hari ini';
    return '$diff hari lagi';
  }
}
