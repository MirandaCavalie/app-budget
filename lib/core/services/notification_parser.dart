import '../constants/peru_banks.dart';
import '../constants/peru_merchants.dart';
import '../utils/currency_formatter.dart';

class ParsedTransaction {
  final double amount;
  final String currency;
  final String? merchantName;
  final String? bankId;
  final String type;
  final String rawText;
  final double confidence;
  final String? suggestedCategoryId;
  final DateTime date;

  ParsedTransaction({
    required this.amount,
    required this.currency,
    this.merchantName,
    this.bankId,
    required this.type,
    required this.rawText,
    required this.confidence,
    this.suggestedCategoryId,
    required this.date,
  });
}

class NotificationParser {
  /// Parse a Peruvian bank notification text.
  /// Returns null if unable to parse.
  ParsedTransaction? parse(String text) {
    if (text.trim().isEmpty) return null;

    for (final bank in peruBanks) {
      for (final pattern in bank.notificationPatterns) {
        final match = pattern.firstMatch(text);
        if (match != null) {
          return _buildTransaction(
            text: text,
            match: match,
            bank: bank,
          );
        }
      }
    }

    return _tryGenericParse(text);
  }

  ParsedTransaction? _buildTransaction({
    required String text,
    required RegExpMatch match,
    required PeruBank bank,
  }) {
    final amountStr = match.group(1);
    if (amountStr == null) return null;

    final amount = CurrencyFormatter.parseAmount(amountStr);
    if (amount == null || amount <= 0) return null;

    String? merchant =
        match.groupCount >= 2 ? match.group(2)?.trim() : null;
    if (merchant != null && merchant.isEmpty) merchant = null;

    final currency = CurrencyFormatter.detectCurrency(text);
    final type = _detectTransactionType(text, bank.id);
    final categoryId = _categorizeMerchant(merchant, bank.id);

    return ParsedTransaction(
      amount: amount,
      currency: currency,
      merchantName: merchant,
      bankId: bank.id,
      type: type,
      rawText: text,
      confidence: 0.85,
      suggestedCategoryId: categoryId,
      date: DateTime.now(),
    );
  }

  String _detectTransactionType(String text, String bankId) {
    final lower = text.toLowerCase();

    if (lower.contains('recibiste') ||
        lower.contains('deposito') ||
        lower.contains('abono') ||
        lower.contains('transferencia recibida')) {
      return 'income';
    }

    if (lower.contains('transferencia') ||
        lower.contains('enviaste') ||
        lower.contains('plin enviado') ||
        (bankId == 'yape' && lower.contains('enviaste'))) {
      return 'transfer';
    }

    return 'expense';
  }

  String? _categorizeMerchant(String? merchant, String bankId) {
    if (merchant == null) return null;

    if (bankId == 'yape' || bankId == 'plin') {
      return 'yape_plin';
    }

    final merchantLower = merchant.toLowerCase();
    for (final entry in peruMerchantCategories.entries) {
      if (merchantLower.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
  }

  ParsedTransaction? _tryGenericParse(String text) {
    final genericPattern = RegExp(
      r'(?:compra|pago|cargo|consumo|operaci[oó]n|transferencia).*?(?:S/|PEN|\$|USD)\s*([\d,]+\.?\d*)',
      caseSensitive: false,
    );

    final match = genericPattern.firstMatch(text);
    if (match == null) return null;

    final amountStr = match.group(1);
    if (amountStr == null) return null;

    final amount = CurrencyFormatter.parseAmount(amountStr);
    if (amount == null || amount <= 0) return null;

    return ParsedTransaction(
      amount: amount,
      currency: CurrencyFormatter.detectCurrency(text),
      merchantName: null,
      bankId: null,
      type: _detectTransactionType(text, ''),
      rawText: text,
      confidence: 0.5,
      suggestedCategoryId: null,
      date: DateTime.now(),
    );
  }
}
