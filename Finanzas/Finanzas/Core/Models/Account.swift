import Foundation
import SwiftData

@Model
final class Account {
    var id: UUID
    var remoteId: Int?
    var name: String
    var bank: String?
    var accountTypeRaw: String
    var currencyRaw: String
    var initialBalance: Decimal

    @Relationship(deleteRule: .cascade, inverse: \Transaction.account)
    var transactions: [Transaction]

    var accountType: AccountType {
        get { AccountType(rawValue: accountTypeRaw) ?? .debit }
        set { accountTypeRaw = newValue.rawValue }
    }

    var currency: SupportedCurrency {
        get { SupportedCurrency(rawValue: currencyRaw) ?? .USD }
        set { currencyRaw = newValue.rawValue }
    }

    var currentBalance: Decimal {
        let transactionSum = transactions.reduce(Decimal.zero) { sum, transaction in
            switch transaction.transactionType {
            case .income:
                return sum + transaction.amount
            case .expense:
                return sum - transaction.amount
            case .transfer:
                return sum - transaction.amount
            }
        }
        return initialBalance + transactionSum
    }

    init(
        name: String,
        bank: String? = nil,
        accountType: AccountType,
        currency: SupportedCurrency,
        initialBalance: Decimal = 0
    ) {
        self.id = UUID()
        self.name = name
        self.bank = bank
        self.accountTypeRaw = accountType.rawValue
        self.currencyRaw = currency.rawValue
        self.initialBalance = initialBalance
        self.transactions = []
    }
}

enum AccountType: String, Codable, CaseIterable, Identifiable {
    case debit
    case credit
    case cash
    case investment

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .debit: return String(localized: "Debito")
        case .credit: return String(localized: "Credito")
        case .cash: return String(localized: "Efectivo")
        case .investment: return String(localized: "Inversion")
        }
    }

    var systemImage: String {
        switch self {
        case .debit: return "creditcard.fill"
        case .credit: return "creditcard.trianglebadge.exclamationmark.fill"
        case .cash: return "banknote.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        }
    }
}
