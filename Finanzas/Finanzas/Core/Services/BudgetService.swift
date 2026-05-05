import Foundation
import SwiftData

@Observable
final class BudgetService {
    static let shared = BudgetService()

    private init() {}

    func create(
        category: TransactionCategory,
        monthlyLimit: Decimal,
        currency: SupportedCurrency,
        month: Int,
        year: Int,
        context: ModelContext
    ) throws {
        let budget = Budget(
            category: category,
            monthlyLimit: monthlyLimit,
            currency: currency,
            month: month,
            year: year
        )

        context.insert(budget)
        try context.save()
    }

    func calculateSpent(
        for budget: Budget,
        transactions: [Transaction]
    ) -> Decimal {
        transactions
            .filter { transaction in
                transaction.category == budget.category &&
                transaction.transactionType == .expense &&
                Calendar.current.component(.month, from: transaction.date) == budget.month &&
                Calendar.current.component(.year, from: transaction.date) == budget.year
            }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    func spentPercentage(for budget: Budget, transactions: [Transaction]) -> Double {
        guard budget.monthlyLimit > 0 else { return 0 }
        let spent = calculateSpent(for: budget, transactions: transactions)
        return NSDecimalNumber(decimal: spent / budget.monthlyLimit).doubleValue * 100
    }

    func budgetAlert(for budget: Budget, transactions: [Transaction]) -> BudgetAlert? {
        let percentage = spentPercentage(for: budget, transactions: transactions)

        if percentage >= 100 {
            return .exceeded(percentage: percentage)
        } else if percentage >= 80 {
            return .warning(percentage: percentage)
        } else if percentage >= 50 {
            return .halfway(percentage: percentage)
        }
        return nil
    }
}

enum BudgetAlert {
    case halfway(percentage: Double)
    case warning(percentage: Double)
    case exceeded(percentage: Double)

    var message: String {
        switch self {
        case .halfway(let pct):
            return String(localized: "Llevas el \(Int(pct))% de tu presupuesto")
        case .warning(let pct):
            return String(localized: "Cuidado: llevas el \(Int(pct))% de tu presupuesto")
        case .exceeded(let pct):
            return String(localized: "Excediste tu presupuesto (\(Int(pct))%)")
        }
    }
}
