import Foundation

enum MexicoBankPatterns {
    static let all: [BankPattern] = [bbva, santander, citibanamex, banorte]

    static let bbva = BankPattern(
        bank: .bbvaMexico,
        currency: .MXN,
        patterns: [
            NotificationPattern(
                pattern: #"BBVA:?\s*[Cc]ompra\s+por\s+\$?([\d,.]+)\s*(?:MXN)?\s*en\s+(.+?)(?:\.\s*[Ss]aldo|$)"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"BBVA:?\s*[Rr]etiro\s+(?:de\s+)?\$?([\d,.]+)\s*(?:MXN)?\s*(?:en\s+)?(.+?)(?:\.|$)"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"BBVA:?\s*[Tt]ransferencia\s+enviada\s+por\s+\$?([\d,.]+)\s*(?:a\s+)?(.+?)(?:\.|$)"#,
                transactionType: .transfer
            ),
            NotificationPattern(
                pattern: #"BBVA:?\s*[Tt]ransferencia\s+recibida\s+por\s+\$?([\d,.]+)\s*(?:de\s+)?(.+?)(?:\.|$)"#,
                transactionType: .income
            ),
            NotificationPattern(
                pattern: #"BBVA:?\s*[Dd]eposito\s+(?:de\s+)?\$?([\d,.]+)\s*(.+?)(?:\.|$)"#,
                transactionType: .income
            ),
        ]
    )

    static let santander = BankPattern(
        bank: .santanderMexico,
        currency: .MXN,
        patterns: [
            NotificationPattern(
                pattern: #"Santander:?\s*[Cc]argo\s+\$?([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Santander:?\s*[Aa]bono\s+\$?([\d,.]+)\s+(.+?)$"#,
                transactionType: .income
            ),
            NotificationPattern(
                pattern: #"Santander:?\s*[Cc]ompra\s+(?:por\s+)?\$?([\d,.]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let citibanamex = BankPattern(
        bank: .citibanamex,
        currency: .MXN,
        patterns: [
            NotificationPattern(
                pattern: #"Citibanamex:?\s*[Cc]argo\s+en\s+tu\s+\w+\s+por\s+\$?([\d,.]+)\s*(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Citibanamex:?\s*[Cc]ompra\s+(?:por\s+)?\$?([\d,.]+)\s*(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let banorte = BankPattern(
        bank: .banorte,
        currency: .MXN,
        patterns: [
            NotificationPattern(
                pattern: #"Banorte:?\s*[Cc]ompra\s+\$?([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"Banorte:?\s*[Cc]argo\s+\$?([\d,.]+)\s+(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )
}
