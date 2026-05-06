import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

enum TransactionType {
  @JsonValue('expense')
  expense,
  @JsonValue('income')
  income,
  @JsonValue('transfer')
  transfer,
}

enum TransactionSource {
  @JsonValue('manual')
  manual,
  @JsonValue('email')
  email,
  @JsonValue('notification')
  notification,
  @JsonValue('shortcut')
  shortcut,
}

enum Currency {
  @JsonValue('PEN')
  PEN,
  @JsonValue('USD')
  USD,
}

@freezed
class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required String id,
    required double amount,
    required Currency currency,
    double? amountUsd,
    double? exchangeRate,
    required String description,
    required String categoryId,
    String? merchantName,
    String? bankId,
    required TransactionType type,
    required TransactionSource source,
    required DateTime date,
    DateTime? createdAt,
    String? rawNotificationText,
    double? parseConfidence,
    String? accountId,
    String? notes,
    @Default(false) bool isRecurring,
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
