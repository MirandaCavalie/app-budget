import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../data/models/account_model.dart';

class AccountState {
  final List<AccountModel> accounts;
  final bool isLoading;
  final String? error;

  const AccountState({
    this.accounts = const [],
    this.isLoading = false,
    this.error,
  });

  AccountState copyWith({
    List<AccountModel>? accounts,
    bool? isLoading,
    String? error,
  }) {
    return AccountState(
      accounts: accounts ?? this.accounts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  double get totalBalance => accounts.fold(0, (sum, a) => sum + a.balance);
}

final accountProvider =
    StateNotifierProvider<AccountNotifier, AccountState>((ref) {
  return AccountNotifier(apiClient: ref.watch(apiClientProvider));
});

class AccountNotifier extends StateNotifier<AccountState> {
  final ApiClient apiClient;

  AccountNotifier({required this.apiClient}) : super(const AccountState());

  Future<void> loadAccounts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.get(ApiEndpoints.accounts);
      final list = (response.data as List)
          .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(accounts: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al cargar cuentas',
      );
    }
  }

  Future<void> createAccount(AccountModel account) async {
    try {
      await apiClient.post(ApiEndpoints.accounts, data: account.toJson());
      state = state.copyWith(accounts: [...state.accounts, account]);
    } catch (e) {
      state = state.copyWith(error: 'Error al crear cuenta');
    }
  }
}
