import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID
    var remoteId: Int?
    var amount: Decimal
    var currencyRaw: String
    var amountUSD: Decimal?
    var merchantName: String
    var categoryRaw: String
    var bank: String?
    var transactionTypeRaw: String
    var sourceRaw: String
    var rawNotificationText: String?
    var parseConfidence: Float?
    var date: Date
    var createdAt: Date
    var isSynced: Bool
    var account: Account?

    var currency: SupportedCurrency {
        get { SupportedCurrency(rawValue: currencyRaw) ?? .USD }
        set { currencyRaw = newValue.rawValue }
    }

    var category: TransactionCategory {
        get { TransactionCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var transactionType: TransactionType {
        get { TransactionType(rawValue: transactionTypeRaw) ?? .expense }
        set { transactionTypeRaw = newValue.rawValue }
    }

    var source: TransactionSource {
        get { TransactionSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    init(
        amount: Decimal,
        currency: SupportedCurrency,
        merchantName: String,
        category: TransactionCategory,
        bank: String? = nil,
        transactionType: TransactionType = .expense,
        source: TransactionSource = .manual,
        rawNotificationText: String? = nil,
        parseConfidence: Float? = nil,
        date: Date = Date(),
        account: Account? = nil
    ) {
        self.id = UUID()
        self.amount = amount
        self.currencyRaw = currency.rawValue
        self.merchantName = merchantName
        self.categoryRaw = category.rawValue
        self.bank = bank
        self.transactionTypeRaw = transactionType.rawValue
        self.sourceRaw = source.rawValue
        self.rawNotificationText = rawNotificationText
        self.parseConfidence = parseConfidence
        self.date = date
        self.createdAt = Date()
        self.isSynced = false
        self.account = account
    }
}

// MARK: - Enums

enum SupportedCurrency: String, Codable, CaseIterable, Identifiable {
    case MXN, ARS, COP, CLP, PEN, USD, BRL

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .MXN: return "$"
        case .ARS: return "$"
        case .COP: return "$"
        case .CLP: return "$"
        case .PEN: return "S/"
        case .USD: return "$"
        case .BRL: return "R$"
        }
    }

    var displayName: String {
        switch self {
        case .MXN: return "Peso mexicano"
        case .ARS: return "Peso argentino"
        case .COP: return "Peso colombiano"
        case .CLP: return "Peso chileno"
        case .PEN: return "Sol peruano"
        case .USD: return "Dolar estadounidense"
        case .BRL: return "Real brasileno"
        }
    }

    var decimalPlaces: Int {
        switch self {
        case .COP, .CLP: return 0
        default: return 2
        }
    }

    var locale: Locale {
        switch self {
        case .MXN: return Locale(identifier: "es_MX")
        case .ARS: return Locale(identifier: "es_AR")
        case .COP: return Locale(identifier: "es_CO")
        case .CLP: return Locale(identifier: "es_CL")
        case .PEN: return Locale(identifier: "es_PE")
        case .USD: return Locale(identifier: "en_US")
        case .BRL: return Locale(identifier: "pt_BR")
        }
    }
}

enum TransactionCategory: String, Codable, CaseIterable, Identifiable {
    case groceries
    case transport
    case restaurants
    case entertainment
    case utilities
    case transfer
    case salary
    case shopping
    case health
    case education
    case housing
    case savings
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .groceries: return String(localized: "Supermercado")
        case .transport: return String(localized: "Transporte")
        case .restaurants: return String(localized: "Restaurantes")
        case .entertainment: return String(localized: "Entretenimiento")
        case .utilities: return String(localized: "Servicios")
        case .transfer: return String(localized: "Transferencia")
        case .salary: return String(localized: "Salario")
        case .shopping: return String(localized: "Compras")
        case .health: return String(localized: "Salud")
        case .education: return String(localized: "Educacion")
        case .housing: return String(localized: "Vivienda")
        case .savings: return String(localized: "Ahorro")
        case .other: return String(localized: "Otro")
        }
    }

    var systemImage: String {
        switch self {
        case .groceries: return "cart.fill"
        case .transport: return "car.fill"
        case .restaurants: return "fork.knife"
        case .entertainment: return "tv.fill"
        case .utilities: return "bolt.fill"
        case .transfer: return "arrow.left.arrow.right"
        case .salary: return "banknote.fill"
        case .shopping: return "bag.fill"
        case .health: return "heart.fill"
        case .education: return "book.fill"
        case .housing: return "house.fill"
        case .savings: return "dollarsign.arrow.circlepath"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .groceries: return "green"
        case .transport: return "blue"
        case .restaurants: return "orange"
        case .entertainment: return "purple"
        case .utilities: return "yellow"
        case .transfer: return "gray"
        case .salary: return "mint"
        case .shopping: return "pink"
        case .health: return "red"
        case .education: return "indigo"
        case .housing: return "brown"
        case .savings: return "teal"
        case .other: return "secondary"
        }
    }
}

enum TransactionType: String, Codable {
    case expense
    case income
    case transfer
}

enum TransactionSource: String, Codable {
    case manual
    case notification
    case emailSync = "email_sync"
    case bankSync = "bank_sync"
}
