import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_model.freezed.dart';
part 'account_model.g.dart';

enum AccountType {
  @JsonValue('cash')
  cash,
  @JsonValue('debit')
  debit,
  @JsonValue('credit')
  credit,
  @JsonValue('savings')
  savings,
}

@freezed
class AccountModel with _$AccountModel {
  const factory AccountModel({
    required String id,
    required String userId,
    required String name,
    required AccountType type,
    String? bankId,
    required String currency,
    required double balance,
    @Default(true) bool isActive,
    DateTime? createdAt,
  }) = _AccountModel;

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);
}
