import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../data/models/transaction_model.dart';

class TransactionState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  const TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 0,
  });

  TransactionState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier(apiClient: ref.watch(apiClientProvider));
});

class TransactionNotifier extends StateNotifier<TransactionState> {
  final ApiClient apiClient;

  TransactionNotifier({required this.apiClient})
      : super(const TransactionState());

  Future<void> loadTransactions({
    int? month,
    int? year,
    String? categoryId,
    String? type,
    String? currency,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final params = <String, dynamic>{
        'page': 1,
        'limit': 20,
      };
      if (month != null) params['month'] = month;
      if (year != null) params['year'] = year;
      if (categoryId != null) params['category_id'] = categoryId;
      if (type != null) params['type'] = type;
      if (currency != null) params['currency'] = currency;

      final response = await apiClient.get(
        ApiEndpoints.transactions,
        queryParameters: params,
      );
      final list = (response.data as List)
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();

      state = state.copyWith(
        transactions: list,
        isLoading: false,
        currentPage: 1,
        hasMore: list.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al cargar movimientos',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true);

    try {
      final nextPage = state.currentPage + 1;
      final response = await apiClient.get(
        ApiEndpoints.transactions,
        queryParameters: {'page': nextPage, 'limit': 20},
      );
      final list = (response.data as List)
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();

      state = state.copyWith(
        transactions: [...state.transactions, ...list],
        isLoading: false,
        currentPage: nextPage,
        hasMore: list.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> createTransaction(TransactionModel transaction) async {
    try {
      await apiClient.post(
        ApiEndpoints.transactions,
        data: transaction.toJson(),
      );
      state = state.copyWith(
        transactions: [transaction, ...state.transactions],
      );
    } catch (e) {
      state = state.copyWith(error: 'Error al guardar movimiento');
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await apiClient.delete('${ApiEndpoints.transactions}/$id');
      state = state.copyWith(
        transactions: state.transactions.where((t) => t.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: 'Error al eliminar movimiento');
    }
  }
}
