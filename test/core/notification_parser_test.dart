import 'package:flutter_test/flutter_test.dart';
import 'package:finanzas/core/services/notification_parser.dart';

void main() {
  late NotificationParser parser;

  setUp(() {
    parser = NotificationParser();
  });

  group('BCP notifications', () {
    test('parses BCP purchase notification', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/150.00 en TOTTUS',
      );
      expect(result, isNotNull);
      expect(result!.amount, 150.00);
      expect(result.currency, 'PEN');
      expect(result.bankId, 'bcp');
      expect(result.merchantName, contains('TOTTUS'));
      expect(result.type, 'expense');
      expect(result.suggestedCategoryId, 'food');
    });

    test('parses BCP transfer', () {
      final result = parser.parse(
        'BCP: Transferencia enviada S/500.00 a cuenta destino',
      );
      expect(result, isNotNull);
      expect(result!.amount, 500.00);
      expect(result.type, 'transfer');
    });

    test('parses BCP with USD', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por \$50.00 en AMAZON',
      );
      expect(result, isNotNull);
      expect(result!.amount, 50.00);
      expect(result.currency, 'USD');
      expect(result.suggestedCategoryId, 'shopping');
    });
  });

  group('Yape notifications', () {
    test('parses Yape sent payment', () {
      final result = parser.parse('Yape: Enviaste S/50 a Juan Garcia');
      expect(result, isNotNull);
      expect(result!.amount, 50.00);
      expect(result.currency, 'PEN');
      expect(result.bankId, 'yape');
      expect(result.merchantName, 'Juan Garcia');
      expect(result.type, 'transfer');
    });

    test('parses Yape received payment', () {
      final result = parser.parse('Yape: Recibiste S/100 de Maria Lopez');
      expect(result, isNotNull);
      expect(result!.amount, 100.00);
      expect(result.type, 'income');
      expect(result.merchantName, 'Maria Lopez');
    });

    test('parses Yape merchant payment', () {
      final result = parser.parse('Yape: Pagaste S/25.50 en Tambo+');
      expect(result, isNotNull);
      expect(result!.amount, 25.50);
      expect(result.merchantName, contains('Tambo'));
      expect(result.suggestedCategoryId, 'yape_plin');
    });

    test('parses Yape with large amount', () {
      final result = parser.parse('Yape: Enviaste S/1,500.00 a Pedro Ruiz');
      expect(result, isNotNull);
      expect(result!.amount, 1500.00);
    });
  });

  group('Interbank notifications', () {
    test('parses Interbank purchase', () {
      final result = parser.parse(
        'Interbank: Compra con tu tarjeta S/89.90 RAPPI',
      );
      expect(result, isNotNull);
      expect(result!.amount, 89.90);
      expect(result.bankId, 'interbank');
    });

    test('parses Interbank Plin', () {
      final result = parser.parse(
        'Interbank: Plin enviado S/30 a 987654321',
      );
      expect(result, isNotNull);
      expect(result!.amount, 30.00);
      expect(result.bankId, 'interbank');
    });
  });

  group('BBVA notifications', () {
    test('parses BBVA purchase', () {
      final result = parser.parse(
        'BBVA: Consumo aprobado S/120.00 en PLAZA VEA',
      );
      expect(result, isNotNull);
      expect(result!.amount, 120.00);
      expect(result.bankId, 'bbva');
      expect(result.suggestedCategoryId, 'food');
    });

    test('parses BBVA Plin', () {
      final result = parser.parse('BBVA: Plin enviado S/45.00');
      expect(result, isNotNull);
      expect(result!.amount, 45.00);
      expect(result.bankId, 'bbva');
    });

    test('parses BBVA with compra keyword', () {
      final result = parser.parse(
        'BBVA: Compra aprobada S/250.00 en SAGA FALABELLA',
      );
      expect(result, isNotNull);
      expect(result!.amount, 250.00);
      expect(result.suggestedCategoryId, 'shopping');
    });
  });

  group('Scotiabank notifications', () {
    test('parses Scotiabank purchase', () {
      final result = parser.parse(
        'Scotiabank: Compra con tarjeta S/67.50 en CINEPLANET',
      );
      expect(result, isNotNull);
      expect(result!.amount, 67.50);
      expect(result.bankId, 'scotiabank');
      expect(result.suggestedCategoryId, 'entertainment');
    });
  });

  group('Currency detection', () {
    test('detects PEN from S/', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/100.00 en OXXO',
      );
      expect(result!.currency, 'PEN');
    });

    test('detects USD from \$', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por \$50.00 en AMAZON',
      );
      expect(result!.currency, 'USD');
    });
  });

  group('Amount parsing', () {
    test('parses amount with comma thousands separator', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/1,250.00 en SAGA FALABELLA',
      );
      expect(result!.amount, 1250.00);
    });

    test('parses amount without decimals', () {
      final result = parser.parse('Yape: Enviaste S/50 a Juan');
      expect(result!.amount, 50.00);
    });

    test('parses large amount with thousands', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/12,500.00 en INMOBILIARIA',
      );
      expect(result!.amount, 12500.00);
    });
  });

  group('Merchant categorization', () {
    test('categorizes supermarket', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/200 en WONG',
      );
      expect(result!.suggestedCategoryId, 'food');
    });

    test('categorizes transport', () {
      final result = parser.parse(
        'BBVA: Consumo aprobado S/15.00 en UBER',
      );
      expect(result!.suggestedCategoryId, 'transport');
    });

    test('categorizes entertainment', () {
      final result = parser.parse(
        'Interbank: Compra con tu tarjeta S/35.00 NETFLIX',
      );
      expect(result!.suggestedCategoryId, 'entertainment');
    });

    test('categorizes shopping', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/450 en RIPLEY',
      );
      expect(result!.suggestedCategoryId, 'shopping');
    });

    test('categorizes health', () {
      final result = parser.parse(
        'BBVA: Consumo aprobado S/35.00 en INKAFARMA',
      );
      expect(result!.suggestedCategoryId, 'health');
    });
  });

  group('Transaction type detection', () {
    test('detects expense', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/100 en METRO',
      );
      expect(result!.type, 'expense');
    });

    test('detects income from recibiste', () {
      final result = parser.parse('Yape: Recibiste S/200 de Ana Torres');
      expect(result!.type, 'income');
    });

    test('detects transfer from enviaste', () {
      final result = parser.parse('Yape: Enviaste S/100 a Carlos Perez');
      expect(result!.type, 'transfer');
    });

    test('detects transfer from transferencia', () {
      final result = parser.parse(
        'BCP: Transferencia enviada S/1000.00 a cuenta destino',
      );
      expect(result!.type, 'transfer');
    });
  });

  group('Confidence scores', () {
    test('known bank pattern has high confidence', () {
      final result = parser.parse(
        'BCP: Se realizo una operacion por S/100 en METRO',
      );
      expect(result!.confidence, greaterThanOrEqualTo(0.8));
    });

    test('generic parse has low confidence', () {
      final result = parser.parse('Su compra por S/75.00 ha sido procesada');
      expect(result, isNotNull);
      expect(result!.confidence, lessThan(0.7));
    });
  });

  group('Edge cases', () {
    test('returns null for empty text', () {
      expect(parser.parse(''), isNull);
    });

    test('returns null for whitespace only', () {
      expect(parser.parse('   '), isNull);
    });

    test('returns null for unrelated text', () {
      expect(parser.parse('Hola, como estas?'), isNull);
    });

    test('returns null for text without amounts', () {
      expect(parser.parse('BCP: Tu cuenta ha sido actualizada'), isNull);
    });

    test('generic parse catches unknown bank format', () {
      final result = parser.parse('Su compra por S/75.00 ha sido procesada');
      expect(result, isNotNull);
      expect(result!.amount, 75.00);
      expect(result.confidence, lessThan(0.7));
    });

    test('handles notification with special characters', () {
      final result = parser.parse(
        'Yape: Pagaste S/15.90 en TAMBO+ #123',
      );
      expect(result, isNotNull);
      expect(result!.amount, 15.90);
    });
  });
}
