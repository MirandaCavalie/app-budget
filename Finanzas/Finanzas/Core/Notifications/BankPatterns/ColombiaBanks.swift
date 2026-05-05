import Foundation

enum ColombiaBankPatterns {
    static let all: [BankPattern] = [bancolombia, nequi, davivienda]

    static let bancolombia = BankPattern(
        bank: .bancolombia,
        currency: .COP,
        patterns: [
            NotificationPattern(
                pattern: #"Bancolombia:?\s*[Cc]ompra\s+(?:aprobada\s+)?por\s+\$?([\d.,]+)\s*(?:COP)?\s*en\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Bancolombia\s+le\s+informa\s+\w+\s+por\s+\$?([\d.,]+)\s*en\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Bancolombia:?\s*[Tt]ransferencia\s+(?:enviada\s+)?por\s+\$?([\d.,]+)\s*(?:a\s+)?(.+?)$"#,
                transactionType: .transfer
            ),
            NotificationPattern(
                pattern: #"Bancolombia:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#,
                transactionType: .income
            ),
        ]
    )

    static let nequi = BankPattern(
        bank: .nequi,
        currency: .COP,
        patterns: [
            NotificationPattern(
                pattern: #"Nequi:?\s*[Ee]nviaste\s+\$?([\d.,]+)\s+a\s+(.+?)$"#,
                transactionType: .transfer
            ),
            NotificationPattern(
                pattern: #"Nequi:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#,
                transactionType: .income
            ),
            NotificationPattern(
                pattern: #"Nequi:?\s*[Cc]ompra\s+(?:por\s+)?\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let davivienda = BankPattern(
        bank: .davivienda,
        currency: .COP,
        patterns: [
            NotificationPattern(
                pattern: #"Davivienda:?\s*[Cc]ompra\s+(?:por\s+)?\$?([\d.,]+)\s*(?:COP)?\s*(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )
}
