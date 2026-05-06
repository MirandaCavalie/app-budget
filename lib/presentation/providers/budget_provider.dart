import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../data/models/budget_model.dart';

class BudgetState {
  final List<BudgetModel> budgets;
  final bool isLoading;
  final String? error;

  const BudgetState({
    this.budgets = const [],
    this.isLoading = false,
    this.error,
  });

  BudgetState copyWith({
    List<BudgetModel>? budgets,
    bool? isLoading,
    String? error,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  double get totalBudgeted =>
      budgets.fold(0, (sum, b) => sum + b.amount);

  double get totalSpent =>
      budgets.fold(0, (sum, b) => sum + b.spent);

  double get percentUsed =>
      totalBudgeted > 0 ? totalSpent / totalBudgeted : 0;
}

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  return BudgetNotifier(apiClient: ref.watch(apiClientProvider));
});

class BudgetNotifier extends StateNotifier<BudgetState> {
  final ApiClient apiClient;

  BudgetNotifier({required this.apiClient}) : super(const BudgetState());

  Future<void> loadBudgets({int? month, int? year}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final now = DateTime.now();
      final response = await apiClient.get(
        ApiEndpoints.budgets,
        queryParameters: {
          'month': month ?? now.month,
          'year': year ?? now.year,
        },
      );
      final list = (response.data as List)
          .map((e) => BudgetModel.fromJson(e as Map<String, dynamic>))
          .toList();

      state = state.copyWith(budgets: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al cargar presupuestos',
      );
    }
  }

  Future<void> createBudget(BudgetModel budget) async {
    try {
      await apiClient.post(ApiEndpoints.budgets, data: budget.toJson());
      state = state.copyWith(budgets: [...state.budgets, budget]);
    } catch (e) {
      state = state.copyWith(error: 'Error al crear presupuesto');
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await apiClient.delete('${ApiEndpoints.budgets}/$id');
      state = state.copyWith(
        budgets: state.budgets.where((b) => b.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: 'Error al eliminar presupuesto');
    }
  }
}
