import Foundation

enum ArgentinaBankPatterns {
    static let all: [BankPattern] = [mercadoPago, galicia, uala]

    static let mercadoPago = BankPattern(
        bank: .mercadoPago,
        currency: .ARS,
        patterns: [
            NotificationPattern(
                pattern: #"Mercado\s*Pago:?\s*[Pp]agaste\s+\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Mercado\s*Pago:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#,
                transactionType: .income
            ),
            NotificationPattern(
                pattern: #"Mercado\s*Pago:?\s*[Ee]nviaste\s+\$?([\d.,]+)\s+a\s+(.+?)$"#,
                transactionType: .transfer
            ),
        ]
    )

    static let galicia = BankPattern(
        bank: .galicia,
        currency: .ARS,
        patterns: [
            NotificationPattern(
                pattern: #"(?:Banco\s+)?Galicia:?\s*[Cc]onsumo\s+de\s+\$?([\d.,]+)\s+en\s+(.+?)\s+con\s+tu"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"(?:Banco\s+)?Galicia:?\s*[Cc]ompra\s+(?:de\s+)?\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let uala = BankPattern(
        bank: .uala,
        currency: .ARS,
        patterns: [
            NotificationPattern(
                pattern: #"Ual[aá]:?\s*[Cc]ompra\s+(?:por\s+)?\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Ual[aá]:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#,
                transactionType: .income
            ),
        ]
    )
}
