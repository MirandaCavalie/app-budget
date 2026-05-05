import Foundation

struct ParsedTransaction {
    let amount: Decimal
    let currency: SupportedCurrency
    let merchant: String
    let bank: BankIdentifier
    let transactionType: TransactionType
    let rawText: String
    let confidence: Float
    let suggestedCategory: TransactionCategory
    let date: Date
}

final class NotificationParser {
    private let allPatterns: [BankPattern]
    private let categorizer: MerchantCategorizer

    init() {
        self.allPatterns =
            MexicoBankPatterns.all +
            ArgentinaBankPatterns.all +
            ColombiaBankPatterns.all +
            ChileBankPatterns.all +
            PeruBankPatterns.all +
            ApplePayPatterns.all
        self.categorizer = MerchantCategorizer()
    }

    func parse(_ text: String) -> ParsedTransaction? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        for bankPattern in allPatterns {
            for pattern in bankPattern.patterns {
                let range = NSRange(trimmed.startIndex..., in: trimmed)
                guard let match = pattern.regex.firstMatch(in: trimmed, range: range) else {
                    continue
                }

                if let transaction = extractTransaction(
                    from: match,
                    text: trimmed,
                    pattern: pattern,
                    bankPattern: bankPattern
                ) {
                    return transaction
                }
            }
        }

        return tryGenericParse(trimmed)
    }

    private func extractTransaction(
        from match: NSTextCheckingResult,
        text: String,
        pattern: NotificationPattern,
        bankPattern: BankPattern
    ) -> ParsedTransaction? {
        guard match.numberOfRanges > pattern.amountGroup,
              let amountRange = Range(match.range(at: pattern.amountGroup), in: text) else {
            return nil
        }

        let amountString = String(text[amountRange])
        guard let amount = CurrencyParser.parseAmount(amountString, currency: bankPattern.currency) else {
            return nil
        }

        var merchant = "Desconocido"
        if match.numberOfRanges > pattern.merchantGroup,
           let merchantRange = Range(match.range(at: pattern.merchantGroup), in: text) {
            merchant = String(text[merchantRange]).trimmingCharacters(in: .whitespaces)
        }

        let type = detectTransactionType(text, patternType: pattern.transactionType)
        let category = categorizer.categorize(merchant)

        return ParsedTransaction(
            amount: amount,
            currency: bankPattern.currency,
            merchant: merchant,
            bank: bankPattern.bank,
            transactionType: type,
            rawText: text,
            confidence: 0.9,
            suggestedCategory: category,
            date: Date()
        )
    }

    private func detectTransactionType(_ text: String, patternType: TransactionType?) -> TransactionType {
        if let patternType { return patternType }

        let lower = text.lowercased()
        let incomeKeywords = ["recibiste", "abono", "deposito", "nomina", "salary", "ingreso", "recibido"]
        let transferKeywords = ["transferencia", "enviaste", "transfer", "envio"]

        if incomeKeywords.contains(where: { lower.contains($0) }) {
            return .income
        } else if transferKeywords.contains(where: { lower.contains($0) }) {
            return .transfer
        }
        return .expense
    }

    private func tryGenericParse(_ text: String) -> ParsedTransaction? {
        let currencyPatterns: [(String, SupportedCurrency)] = [
            (#"S/\s*([\d,.]+)"#, .PEN),
            (#"R\$\s*([\d.,]+)"#, .BRL),
            (#"\$([\d,.]+)\s*MXN"#, .MXN),
            (#"\$([\d,.]+)\s*COP"#, .COP),
            (#"\$([\d,.]+)\s*CLP"#, .CLP),
            (#"\$([\d,.]+)\s*ARS"#, .ARS),
            (#"\$([\d,.]+)"#, .USD),
        ]

        for (pattern, currency) in currencyPatterns {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
                  let amountRange = Range(match.range(at: 1), in: text) else {
                continue
            }

            let amountStr = String(text[amountRange])
            guard let amount = CurrencyParser.parseAmount(amountStr, currency: currency) else {
                continue
            }

            return ParsedTransaction(
                amount: amount,
                currency: currency,
                merchant: "Desconocido",
                bank: .unknown,
                transactionType: detectTransactionType(text, patternType: nil),
                rawText: text,
                confidence: 0.5,
                suggestedCategory: .other,
                date: Date()
            )
        }

        return nil
    }
}

// MARK: - Currency Parser

enum CurrencyParser {
    static func parseAmount(_ string: String, currency: SupportedCurrency) -> Decimal? {
        var cleaned = string

        switch currency {
        case .ARS, .BRL:
            // 15.000,50 -> 15000.50
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
        case .COP, .CLP:
            // 15.000 or 15,000 -> 15000
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: "")
        default:
            // 1,250.00 -> 1250.00
            cleaned = cleaned.replacingOccurrences(of: ",", with: "")
        }

        return Decimal(string: cleaned)
    }
}

// MARK: - Types

struct BankPattern {
    let bank: BankIdentifier
    let currency: SupportedCurrency
    let patterns: [NotificationPattern]
}

struct NotificationPattern {
    let regex: NSRegularExpression
    let amountGroup: Int
    let merchantGroup: Int
    let transactionType: TransactionType?

    init(pattern: String, amountGroup: Int = 1, merchantGroup: Int = 2, transactionType: TransactionType? = nil) {
        self.regex = try! NSRegularExpression(pattern: pattern, options: [])
        self.amountGroup = amountGroup
        self.merchantGroup = merchantGroup
        self.transactionType = transactionType
    }
}

enum BankIdentifier: String, CaseIterable, Codable {
    // Mexico
    case bbvaMexico = "bbva_mx"
    case santanderMexico = "santander_mx"
    case citibanamex
    case banorte
    case hsbcMexico = "hsbc_mx"
    case nuMexico = "nu_mx"

    // Argentina
    case mercadoPago = "mercadopago"
    case galicia
    case bbvaArgentina = "bbva_ar"
    case santanderArgentina = "santander_ar"
    case brubank
    case uala
    case naranjax

    // Colombia
    case bancolombia
    case nequi
    case davivienda
    case bbvaColombia = "bbva_co"

    // Chile
    case bancoEstado = "bancoestado"
    case santanderChile = "santander_cl"
    case bci
    case falabella
    case mach

    // Peru
    case bcp
    case interbank
    case bbvaPeru = "bbva_pe"
    case scotiabank = "scotiabank_pe"
    case yape

    // Universal
    case applePay = "apple_pay"
    case unknown
}
