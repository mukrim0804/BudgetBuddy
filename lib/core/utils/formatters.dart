import 'package:intl/intl.dart';

enum PeriodMode { daily, weekly, monthly, yearly }

class DateRange {
  final DateTime start;
  final DateTime end; // inclusive end-of-day

  const DateRange(this.start, this.end);

  bool contains(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return !normalized.isBefore(start) && !normalized.isAfter(end);
  }
}

class AppFormatters {
  static final NumberFormat _idrNumber = NumberFormat.decimalPattern('id_ID');

  /// Exact integer Rupiah formatting without floating-point artifacts.
  static String rupiah(int amount, {bool withSign = false}) {
    final absFormatted = _idrNumber.format(amount.abs());
    if (amount < 0) return '-Rp $absFormatted';
    if (withSign && amount > 0) return '+Rp $absFormatted';
    return 'Rp $absFormatted';
  }

  /// Compact chart axis format (e.g., 1,5 jt / 250 rb).
  static String compactRupiah(int amount, {required bool isId}) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      final val = (abs / 1000000000).toStringAsFixed(1);
      return '$sign$val${isId ? ' M' : 'B'}';
    }
    if (abs >= 1000000) {
      final val = (abs / 1000000).toStringAsFixed(1);
      return '$sign$val${isId ? ' jt' : 'M'}';
    }
    if (abs >= 1000) {
      final val = (abs / 1000).toStringAsFixed(0);
      return '$sign$val${isId ? ' rb' : 'K'}';
    }
    return '$sign$abs';
  }

  /// ISO-8601 date-only string for deterministic SQLite lexicographical sorting.
  static String toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseIsoDate(String raw) {
    final parts = raw.split('-');
    if (parts.length == 3) {
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    }
    return DateTime.parse(raw);
  }

  static DateRange rangeFor(PeriodMode mode, DateTime anchor) {
    final day = DateTime(anchor.year, anchor.month, anchor.day);
    switch (mode) {
      case PeriodMode.daily:
        return DateRange(day, day);
      case PeriodMode.weekly:
        // ISO week: Monday (1) to Sunday (7)
        final monday = day.subtract(Duration(days: day.weekday - 1));
        final sunday = monday.add(const Duration(days: 6));
        return DateRange(monday, sunday);
      case PeriodMode.monthly:
        final first = DateTime(day.year, day.month, 1);
        final last = DateTime(day.year, day.month + 1, 0);
        return DateRange(first, last);
      case PeriodMode.yearly:
        return DateRange(DateTime(day.year, 1, 1), DateTime(day.year, 12, 31));
    }
  }

  static DateTime shiftAnchor(PeriodMode mode, DateTime anchor, int delta) {
    switch (mode) {
      case PeriodMode.daily:
        return DateTime(anchor.year, anchor.month, anchor.day + delta);
      case PeriodMode.weekly:
        return DateTime(anchor.year, anchor.month, anchor.day + (delta * 7));
      case PeriodMode.monthly:
        return DateTime(anchor.year, anchor.month + delta, 1);
      case PeriodMode.yearly:
        return DateTime(anchor.year + delta, 1, 1);
    }
  }

  static const _monthsId = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const _monthsFullId = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const _monthsEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _monthsFullEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String shortMonth(int month, {required bool isId}) {
    final idx = (month - 1).clamp(0, 11);
    return isId ? _monthsId[idx] : _monthsEn[idx];
  }

  static String formatDate(DateTime dt, {required bool isId}) {
    final m = shortMonth(dt.month, isId: isId);
    return '${dt.day.toString().padLeft(2, '0')} $m ${dt.year}';
  }

  static String formatPeriodLabel(
    PeriodMode mode,
    DateTime anchor, {
    required bool isId,
  }) {
    final range = rangeFor(mode, anchor);
    switch (mode) {
      case PeriodMode.daily:
        return formatDate(range.start, isId: isId);
      case PeriodMode.weekly:
        final s = '${range.start.day} ${shortMonth(range.start.month, isId: isId)}';
        final e = '${range.end.day} ${shortMonth(range.end.month, isId: isId)} ${range.end.year}';
        return '$s – $e';
      case PeriodMode.monthly:
        final list = isId ? _monthsFullId : _monthsFullEn;
        return '${list[anchor.month - 1]} ${anchor.year}';
      case PeriodMode.yearly:
        return '${anchor.year}';
    }
  }
}
