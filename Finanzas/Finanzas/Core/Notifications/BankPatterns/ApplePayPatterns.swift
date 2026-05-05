import Foundation

enum ApplePayPatterns {
    static let all: [BankPattern] = [applePay]

    static let applePay = BankPattern(
        bank: .applePay,
        currency: .USD,
        patterns: [
            NotificationPattern(
                pattern: #"[Pp]agaste\s+\$?([\d,.]+)\s*(MXN|ARS|COP|CLP|PEN|USD|BRL)?\s+(?:a\s+)?(.+?)$"#,
                amountGroup: 1,
                merchantGroup: 3,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"[Pp]ayment\s+of\s+\$?([\d,.]+)\s+to\s+(.+?)$"#,
                transactionType: .expense
            ),
            NotificationPattern(
                pattern: #"[Yy]ou\s+paid\s+\$?([\d,.]+)\s+(?:to\s+)?(.+?)$"#,
                transactionType: .expense
            ),
        ]
    )
}
