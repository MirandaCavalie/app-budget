import Foundation

enum ChileBankPatterns {
    static let all: [BankPattern] = [bancoEstado, falabella, santander]

    static let bancoEstado = BankPattern(
        bank: .bancoEstado,
        currency: .CLP,
        patterns: [
            NotificationPattern(
                pattern: #"BancoEstado:?\s*[Cc]ompra\s+\$?([\d.,]+)\s*(?:CLP)?\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"BancoEstado:?\s*[Tt]ransferencia\s+(?:por\s+)?\$?([\d.,]+)\s*(?:a\s+)?(.+?)$"#,
                transactionType: .transfer
            ),
        ]
    )

    static let falabella = BankPattern(
        bank: .falabella,
        currency: .CLP,
        patterns: [
            NotificationPattern(
                pattern: #"(?:CMR\s+)?Falabella:?\s*[Cc]ompra\s+\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )

    static let santander = BankPattern(
        bank: .santanderChile,
        currency: .CLP,
        patterns: [
            NotificationPattern(
                pattern: #"Santander:?\s*[Cc]ompra\s+\$?([\d.,]+)\s*(?:CLP)?\s+(?:en\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )
}
