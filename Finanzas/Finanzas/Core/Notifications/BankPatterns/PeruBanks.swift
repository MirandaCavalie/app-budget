import Foundation

enum PeruBankPatterns {
    static let all: [BankPattern] = [bcp, interbank, yape, bbvaPeru]

    static let bcp = BankPattern(
        bank: .bcp,
        currency: .PEN,
        patterns: [
            NotificationPattern(
                pattern: #"BCP:?\s*[Oo]peraci[oó]n\s+realizada\s+S/?\s*([\d,.]+)\s*(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"BCP:?\s*[Cc]ompra\s+con\s+tarjeta\s+S/?\s*([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"BCP:?\s*[Tt]ransferencia\s+(?:enviada\s+)?(?:por\s+)?S/?\s*([\d,.]+)\s*(?:a\s+)?(.+?)$"#,
                transactionType: .transfer
            ),
            NotificationPattern(
                pattern: #"BCP:?\s*[Dd]eposito\s+(?:de\s+)?S/?\s*([\d,.]+)\s*(.+?)$"#,
                transactionType: .income
            ),
        ]
    )

    static let interbank = BankPattern(
        bank: .interbank,
        currency: .PEN,
        patterns: [
            NotificationPattern(
                pattern: #"Interbank:?\s*[Cc]ompra\s+con\s+tu\s+tarjeta\s+S/?\s*([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Interbank:?\s*[Oo]peraci[oó]n\s+S/?\s*([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let yape = BankPattern(
        bank: .yape,
        currency: .PEN,
        patterns: [
            NotificationPattern(
                pattern: #"Yape:?\s*[Ee]nviaste\s+S/?\s*([\d,.]+)\s+a\s+(.+?)$"#,
                transactionType: .transfer
            ),
            NotificationPattern(
                pattern: #"Yape:?\s*[Rr]ecibiste\s+S/?\s*([\d,.]+)\s+de\s+(.+?)$"#,
                transactionType: .income
            ),
            NotificationPattern(
                pattern: #"Yape:?\s*[Pp]agaste\s+S/?\s*([\d,.]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let bbvaPeru = BankPattern(
        bank: .bbvaPeru,
        currency: .PEN,
        patterns: [
            NotificationPattern(
                pattern: #"BBVA:?\s*[Cc]ompra\s+(?:por\s+)?S/?\s*([\d,.]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )
}
