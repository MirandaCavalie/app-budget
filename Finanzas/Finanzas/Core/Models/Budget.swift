import Foundation
import SwiftData

@Model
final class Budget {
    var id: UUID
    var remoteId: Int?
    var categoryRaw: String
    var monthlyLimit: Decimal
    var currencyRaw: String
    var month: Int
    var year: Int
    var isSynced: Bool

    var category: TransactionCategory {
        get { TransactionCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var currency: SupportedCurrency {
        get { SupportedCurrency(rawValue: currencyRaw) ?? .USD }
        set { currencyRaw = newValue.rawValue }
    }

    init(
        category: TransactionCategory,
        monthlyLimit: Decimal,
        currency: SupportedCurrency,
        month: Int,
        year: Int
    ) {
        self.id = UUID()
        self.categoryRaw = category.rawValue
        self.monthlyLimit = monthlyLimit
        self.currencyRaw = currency.rawValue
        self.month = month
        self.year = year
        self.isSynced = false
    }
}
