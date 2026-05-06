import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'es_PE').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('dd/MM', 'es_PE').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm', 'es_PE').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Hoy';
    if (diff.inDays == 1) return 'Ayer';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} dias';
    return formatDate(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'es_PE').format(date);
  }

  static String formatMonth(int month) {
    final date = DateTime(2024, month);
    return DateFormat('MMMM', 'es_PE').format(date);
  }
}
