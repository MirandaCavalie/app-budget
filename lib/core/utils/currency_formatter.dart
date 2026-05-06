import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String formatPEN(double amount) {
    final formatter = NumberFormat('#,##0.00', 'es_PE');
    return 'S/ ${formatter.format(amount)}';
  }

  static String formatUSD(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '\$ ${formatter.format(amount)}';
  }

  static String format(double amount, String currency) {
    switch (currency) {
      case 'PEN':
        return formatPEN(amount);
      case 'USD':
        return formatUSD(amount);
      default:
        return formatPEN(amount);
    }
  }

  /// Parse amount from notification string.
  /// Handles: "1,250.00", "1250.00", "1250", "1,250"
  static double? parseAmount(String text) {
    String cleaned = text.replaceAll(RegExp(r'[S/\$PEN\sUSD]'), '');
    cleaned = cleaned.replaceAll(',', '');
    return double.tryParse(cleaned);
  }

  /// Detect currency from notification text
  static String detectCurrency(String text) {
    if (text.contains('S/') ||
        text.contains('PEN') ||
        text.contains('soles')) {
      return 'PEN';
    }
    if (text.contains('\$') ||
        text.contains('USD') ||
        text.contains('dolar')) {
      return 'USD';
    }
    return 'PEN';
  }
}
