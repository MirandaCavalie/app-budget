import Foundation

@Observable
final class DashboardViewModel {
    var selectedMonth: Int
    var selectedYear: Int
    var currency: SupportedCurrency = .MXN

    var totalIncome: Decimal = 0
    var totalExpenses: Decimal = 0
    var netBalance: Decimal = 0
    var categoryBreakdown: [CategorySpending] = []
    var budgetAlerts: [BudgetAlertItem] = []

    init() {
        let now = Date()
        self.selectedMonth = Calendar.current.component(.month, from: now)
        self.selectedYear = Calendar.current.component(.year, from: now)
    }

    func update(transactions: [Transaction], budgets: [Budget]) {
        totalIncome = transactions
            .filter { $0.transactionType == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }

        totalExpenses = transactions
            .filter { $0.transactionType == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }

        netBalance = totalIncome - totalExpenses

        // Category breakdown (expenses only)
        var categoryMap: [TransactionCategory: Decimal] = [:]
        for transaction in transactions where transaction.transactionType == .expense {
            categoryMap[transaction.category, default: 0] += transaction.amount
        }
        categoryBreakdown = categoryMap
            .map { CategorySpending(category: $0.key, amount: $0.value) }
            .sorted { NSDecimalNumber(decimal: $0.amount).doubleValue > NSDecimalNumber(decimal: $1.amount).doubleValue }

        // Budget alerts
        let budgetService = BudgetService.shared
        budgetAlerts = budgets.compactMap { budget in
            guard let alert = budgetService.budgetAlert(for: budget, transactions: transactions) else {
                return nil
            }
            return BudgetAlertItem(
                category: budget.category,
                message: alert.message,
                color: alertColor(for: alert)
            )
        }
    }

    func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es")
        return formatter.monthSymbols[month - 1].capitalized
    }

    private func alertColor(for alert: BudgetAlert) -> SwiftUI.Color {
        switch alert {
        case .halfway: return .yellow
        case .warning: return .orange
        case .exceeded: return .red
        }
    }
}

struct CategorySpending: Identifiable {
    let category: TransactionCategory
    let amount: Decimal
    var id: String { category.rawValue }
}

struct BudgetAlertItem {
    let category: TransactionCategory
    let message: String
    let color: SwiftUI.Color
}

import SwiftUI
