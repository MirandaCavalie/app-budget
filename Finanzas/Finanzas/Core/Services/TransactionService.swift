import Foundation
import SwiftData

@Observable
final class TransactionService {
    static let shared = TransactionService()

    private init() {}

    func saveFromNotification(_ parsed: ParsedTransaction, context: ModelContext) throws {
        let transaction = Transaction(
            amount: parsed.amount,
            currency: parsed.currency,
            merchantName: parsed.merchant,
            category: parsed.suggestedCategory,
            bank: parsed.bank.rawValue,
            transactionType: parsed.transactionType,
            source: .notification,
            rawNotificationText: parsed.rawText,
            parseConfidence: parsed.confidence,
            date: parsed.date
        )

        context.insert(transaction)
        try context.save()
    }

    func createManual(
        amount: Decimal,
        currency: SupportedCurrency,
        merchantName: String,
        category: TransactionCategory,
        transactionType: TransactionType,
        date: Date,
        account: Account?,
        context: ModelContext
    ) throws {
        let transaction = Transaction(
            amount: amount,
            currency: currency,
            merchantName: merchantName,
            category: category,
            transactionType: transactionType,
            source: .manual,
            date: date,
            account: account
        )

        context.insert(transaction)
        try context.save()
    }

    func syncToRemote(_ transaction: Transaction) async throws {
        let dto = CreateTransactionDTO(
            date: transaction.date,
            description: transaction.merchantName,
            amount: transaction.transactionType == .expense
                ? -NSDecimalNumber(decimal: transaction.amount).doubleValue
                : NSDecimalNumber(decimal: transaction.amount).doubleValue,
            currency: transaction.currency.rawValue,
            category: transaction.category.rawValue,
            bank: transaction.bank ?? "Manual",
            source: transaction.source.rawValue,
            rawNotificationText: transaction.rawNotificationText,
            parseConfidence: transaction.parseConfidence
        )

        let response: RemoteTransactionResponse = try await APIClient.shared.request(
            .createTransaction,
            body: dto
        )

        transaction.remoteId = response.id
        transaction.isSynced = true
    }
}

// MARK: - DTOs

struct CreateTransactionDTO: Encodable {
    let date: Date
    let description: String
    let amount: Double
    let currency: String
    let category: String
    let bank: String
    let source: String
    let rawNotificationText: String?
    let parseConfidence: Float?
}

struct RemoteTransactionResponse: Decodable {
    let id: Int
    let date: String
    let description: String
    let amount: Double
    let currency: String
    let category: String
    let bank: String
}
