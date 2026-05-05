# Notification Engine — Technical Design

**Version:** 1.0
**Last Updated:** 2026-05-04

---

## 1. The iOS Notification Problem

### What iOS Allows

iOS is built on a strict **app sandbox model**. A third-party app **cannot**:
- Read notifications from other apps
- Access the Notification Center contents
- Monitor notification arrival events from other apps
- Use Accessibility APIs to read screen content (Apple rejects apps that abuse this)

iOS **does** allow:
- Processing your own app's push notifications via `UNNotificationServiceExtension`
- Integrating with Siri Shortcuts / App Intents for automation
- Share Extensions to receive content shared by the user
- Background App Refresh for periodic data fetching

### What This Means for Finanzas

We **cannot** automatically intercept bank notifications like Android can. Instead, we use a multi-strategy approach that combines automation (low friction) with manual fallback options.

---

## 2. Capture Strategies

### Strategy A: Siri Shortcuts Automation (PRIMARY)

**How it works:**

iOS Shortcuts app supports "Personal Automations" that trigger on events. One trigger type is "When I receive a notification from [specific app]."

**Flow:**
```
1. User installs Finanzas app
2. Onboarding wizard guides user to create a Shortcut automation:
   - Open Shortcuts app → Automation → + → "Notification"
   - Select bank app (e.g., "BBVA Mexico")
   - Action: "Run Finanzas: Save Transaction"
   - Our App Intent receives the notification body text
3. When bank sends a notification:
   - iOS Shortcuts detects it
   - Runs our App Intent
   - App Intent calls NotificationParser
   - Transaction is saved locally + synced to backend
```

**Implementation:**

```swift
// FinanzasIntents/ParseNotificationIntent.swift
import AppIntents

struct ParseNotificationIntent: AppIntent {
    static var title: LocalizedStringResource = "Guardar transaccion"
    static var description = IntentDescription("Parsea una notificacion bancaria y guarda la transaccion")

    @Parameter(title: "Texto de notificacion")
    var notificationText: String

    static var parameterSummary: some ParameterSummary {
        Summary("Guardar transaccion de \(\.$notificationText)")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let parser = NotificationParser()
        let result = parser.parse(notificationText)

        guard let transaction = result else {
            return .result(dialog: "No pude entender esta notificacion")
        }

        // Save via shared App Group container
        let service = TransactionService.shared
        try await service.saveFromNotification(transaction)

        let formatted = CurrencyFormatter.format(
            amount: transaction.amount,
            currency: transaction.currency
        )
        return .result(
            dialog: "Guardado: \(formatted) en \(transaction.merchant)"
        )
    }
}
```

**Limitations:**
- User must manually set up automations per bank app (one-time)
- On iOS 15-16, some automations require user tap to confirm. iOS 17+ allows most to run without confirmation.
- If user deletes the Shortcut or Shortcuts app resets, automations are lost

**Mitigation:**
- Provide step-by-step visual guide in onboarding
- Deep link to Shortcuts app with pre-configured automation template
- Periodic reminder if no notification transactions detected in 7 days

### Strategy B: Share Extension (SECONDARY)

**How it works:**

The user long-presses a bank notification in Notification Center, taps "Share," and selects "Finanzas." Our Share Extension receives the text content.

**Implementation:**

```swift
// ShareExtension/ShareViewController.swift
import UIKit
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        processSharedContent()
    }

    private func processSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = extensionItem.attachments?.first else {
            close()
            return
        }

        provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) { [weak self] item, error in
            guard let text = item as? String else {
                self?.close()
                return
            }

            let parser = NotificationParser()
            if let transaction = parser.parse(text) {
                // Save to App Group shared container
                TransactionService.shared.saveFromNotification(transaction)
                self?.showConfirmation(transaction)
            } else {
                // Show manual entry pre-filled with text
                self?.showManualEntry(rawText: text)
            }
        }
    }
}
```

**When to use:** For notifications that didn't trigger the Shortcut automation, or for banks where the user hasn't set up automations.

### Strategy C: Email Sync (EXISTING — from budget-tracker)

**How it works:**

The existing budget-tracker already has a production-proven Gmail sync pipeline:
1. Fetches bank notification emails via Gmail API
2. Sends email body to Claude API for structured extraction
3. Claude returns: date, description, amount, currency, category, bank
4. Transactions inserted into database

**For mobile app:**
- Reuse the exact same backend pipeline
- iOS app triggers sync via `POST /api/v1/sync/email`
- Background App Refresh triggers sync periodically
- Most LATAM banks send email + push notification for every transaction

**Supported email senders (extensible):**
```python
BANK_SENDERS = [
    # Peru (existing)
    "alertas@bcp.com.pe",
    "notificaciones@interbank.pe",
    "avisos@bbva.pe",
    "alertas@scotiabank.com.pe",
    # Mexico (new)
    "alertas@bbva.mx",
    "notificaciones@santander.com.mx",
    "avisos@banamex.com",
    "alertas@banorte.com",
    # Argentina (new)
    "notificaciones@mercadopago.com",
    "alertas@galicia.ar",
    "avisos@bbva.com.ar",
    # Colombia (new)
    "alertas@bancolombia.com.co",
    "notificaciones@nequi.com.co",
    # Chile (new)
    "alertas@bancoestado.cl",
    "notificaciones@santander.cl",
]
```

### Strategy D: Belvo Open Banking (PREMIUM)

**How it works:**

Belvo provides direct bank account connections via APIs. After user authorizes their bank account, Belvo syncs transactions automatically.

**Flow:**
```
1. User taps "Connect Bank" in app
2. WebView opens Belvo Connect widget
3. User authenticates with their bank credentials
4. Belvo returns a link_id
5. Backend periodically fetches transactions via Belvo API
6. Transactions mapped to our schema and stored
```

**Coverage (as of 2026):**
- Mexico: BBVA, Santander, Banamex, Banorte, HSBC, Scotiabank (~90% coverage)
- Colombia: Bancolombia, Davivienda, BBVA CO (~70% coverage)
- Brazil: Itau, Bradesco, Banco do Brasil, Nubank (~80% coverage)
- Argentina, Chile, Peru: Limited but growing

**This is a Premium-only feature** due to Belvo's per-connection pricing.

---

## 3. Notification Parser

### 3.1 Architecture

```
Input Text (notification/email/share)
         │
         ▼
┌─────────────────────┐
│  Language Detection  │  Detect: Spanish, Portuguese, English
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│  Bank Identification │  Match against known bank patterns
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│  Regex Extraction    │  Extract: amount, currency, merchant
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│  Confidence Check    │  confidence >= 0.8?
└────┬────────────┬───┘
     │ yes        │ no
     ▼            ▼
┌─────────┐  ┌─────────────────┐
│ Return   │  │ Claude API      │
│ parsed   │  │ classification  │
└─────────┘  └─────────────────┘
```

### 3.2 Data Structures

```swift
struct ParsedTransaction {
    let amount: Decimal
    let currency: SupportedCurrency
    let merchant: String
    let bank: BankIdentifier
    let transactionType: TransactionType
    let rawText: String
    let confidence: Float          // 0.0 - 1.0
    let suggestedCategory: TransactionCategory
    let date: Date
}

enum BankIdentifier: String, CaseIterable {
    // Mexico
    case bbvaMexico = "bbva_mx"
    case santanderMexico = "santander_mx"
    case citibanamex = "citibanamex"
    case banorte = "banorte"
    case hsbcMexico = "hsbc_mx"
    case nuMexico = "nu_mx"

    // Argentina
    case mercadoPago = "mercadopago"
    case galicia = "galicia"
    case bbvaArgentina = "bbva_ar"
    case santanderArgentina = "santander_ar"
    case brubank = "brubank"
    case uala = "uala"
    case naranjax = "naranjax"

    // Colombia
    case bancolombia = "bancolombia"
    case nequi = "nequi"
    case davivienda = "davivienda"
    case bbvaColombia = "bbva_co"

    // Chile
    case bancoEstado = "bancoestado"
    case santanderChile = "santander_cl"
    case bci = "bci"
    case falabella = "falabella"
    case mach = "mach"

    // Peru
    case bcp = "bcp"
    case interbank = "interbank"
    case bbvaPeru = "bbva_pe"
    case scotiabank = "scotiabank_pe"
    case yape = "yape"

    // Universal
    case applePay = "apple_pay"
    case unknown = "unknown"
}
```

### 3.3 Regex Patterns by Bank

```swift
struct BankPattern {
    let bank: BankIdentifier
    let patterns: [NSRegularExpression]
    let amountRegex: NSRegularExpression
    let currencySymbol: String
    let currency: SupportedCurrency
}

// MEXICO PATTERNS

enum MexicoBankPatterns {
    static let bbva = BankPattern(
        bank: .bbvaMexico,
        patterns: [
            // "BBVA: Compra por $350.00 MXN en OXXO. Saldo disponible: $12,450.00"
            try! NSRegularExpression(
                pattern: #"BBVA:?\s*[Cc]ompra\s+por\s+\$?([\d,.]+)\s*(MXN)?\s*en\s+(.+?)(?:\.\s*[Ss]aldo|$)"#
            ),
            // "BBVA: Retiro de $500.00 en cajero"
            try! NSRegularExpression(
                pattern: #"BBVA:?\s*[Rr]etiro\s+(?:de\s+)?\$?([\d,.]+)\s*(?:MXN)?\s*en\s+(.+?)(?:\.|$)"#
            ),
            // "BBVA: Transferencia enviada por $1,000.00"
            try! NSRegularExpression(
                pattern: #"BBVA:?\s*[Tt]ransferencia\s+(?:enviada|recibida)\s+por\s+\$?([\d,.]+)"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d,]+\.?\d*)"#),
        currencySymbol: "$",
        currency: .MXN
    )

    static let santander = BankPattern(
        bank: .santanderMexico,
        patterns: [
            // "Santander: Cargo $1,200.00 AMAZON*MKTPLACE"
            try! NSRegularExpression(
                pattern: #"Santander:?\s*[Cc]argo\s+\$?([\d,.]+)\s+(.+?)$"#
            ),
            // "Santander: Abono $15,000.00 NOMINA"
            try! NSRegularExpression(
                pattern: #"Santander:?\s*[Aa]bono\s+\$?([\d,.]+)\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d,]+\.?\d*)"#),
        currencySymbol: "$",
        currency: .MXN
    )

    static let citibanamex = BankPattern(
        bank: .citibanamex,
        patterns: [
            // "Citibanamex: Cargo en tu TDC por $500.00 en UBER EATS"
            try! NSRegularExpression(
                pattern: #"Citibanamex:?\s*[Cc]argo\s+en\s+tu\s+\w+\s+por\s+\$?([\d,.]+)\s*(?:en\s+)?(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d,]+\.?\d*)"#),
        currencySymbol: "$",
        currency: .MXN
    )

    static let banorte = BankPattern(
        bank: .banorte,
        patterns: [
            // "Banorte: Compra $750.00 LIVERPOOL"
            try! NSRegularExpression(
                pattern: #"Banorte:?\s*[Cc]ompra\s+\$?([\d,.]+)\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d,]+\.?\d*)"#),
        currencySymbol: "$",
        currency: .MXN
    )
}

// ARGENTINA PATTERNS

enum ArgentinaBankPatterns {
    static let mercadoPago = BankPattern(
        bank: .mercadoPago,
        patterns: [
            // "Mercado Pago: Pagaste $2,500 en Rappi"
            try! NSRegularExpression(
                pattern: #"Mercado\s*Pago:?\s*[Pp]agaste\s+\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#
            ),
            // "Mercado Pago: Recibiste $5,000 de Juan"
            try! NSRegularExpression(
                pattern: #"Mercado\s*Pago:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.]+,?\d*)"#),
        currencySymbol: "$",
        currency: .ARS
    )

    static let galicia = BankPattern(
        bank: .galicia,
        patterns: [
            // "Banco Galicia: Consumo de $15,000 en YPF con tu Visa terminada en 4532"
            try! NSRegularExpression(
                pattern: #"(?:Banco\s+)?Galicia:?\s*[Cc]onsumo\s+de\s+\$?([\d.,]+)\s+en\s+(.+?)\s+con\s+tu"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.]+,?\d*)"#),
        currencySymbol: "$",
        currency: .ARS
    )
}

// COLOMBIA PATTERNS

enum ColombiaBankPatterns {
    static let bancolombia = BankPattern(
        bank: .bancolombia,
        patterns: [
            // "Bancolombia: Compra aprobada por $45,000 COP en EXITO"
            try! NSRegularExpression(
                pattern: #"Bancolombia:?\s*[Cc]ompra\s+(?:aprobada\s+)?por\s+\$?([\d.,]+)\s*(?:COP)?\s*en\s+(.+?)$"#
            ),
            // "Bancolombia le informa compra por $89.900 en ALMACENES EXITO"
            try! NSRegularExpression(
                pattern: #"Bancolombia\s+le\s+informa\s+\w+\s+por\s+\$?([\d.,]+)\s*en\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.,]+)"#),
        currencySymbol: "$",
        currency: .COP
    )

    static let nequi = BankPattern(
        bank: .nequi,
        patterns: [
            // "Nequi: Enviaste $50,000 a Juan Garcia"
            try! NSRegularExpression(
                pattern: #"Nequi:?\s*[Ee]nviaste\s+\$?([\d.,]+)\s+a\s+(.+?)$"#
            ),
            // "Nequi: Recibiste $30,000 de Maria"
            try! NSRegularExpression(
                pattern: #"Nequi:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.,]+)"#),
        currencySymbol: "$",
        currency: .COP
    )
}

// CHILE PATTERNS

enum ChileBankPatterns {
    static let bancoEstado = BankPattern(
        bank: .bancoEstado,
        patterns: [
            // "BancoEstado: Compra $25.990 CLP Falabella"
            try! NSRegularExpression(
                pattern: #"BancoEstado:?\s*[Cc]ompra\s+\$?([\d.,]+)\s*(?:CLP)?\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.]+)"#),
        currencySymbol: "$",
        currency: .CLP
    )

    static let falabella = BankPattern(
        bank: .falabella,
        patterns: [
            // "CMR Falabella: Compra $15.990 en Jumbo"
            try! NSRegularExpression(
                pattern: #"(?:CMR\s+)?Falabella:?\s*[Cc]ompra\s+\$?([\d.,]+)\s+(?:en\s+)?(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d.]+)"#),
        currencySymbol: "$",
        currency: .CLP
    )
}

// PERU PATTERNS

enum PeruBankPatterns {
    static let bcp = BankPattern(
        bank: .bcp,
        patterns: [
            // "BCP: Operacion realizada S/150.00 en TOTTUS"
            try! NSRegularExpression(
                pattern: #"BCP:?\s*[Oo]peraci[oó]n\s+realizada\s+S/?\s*([\d,.]+)\s*(?:en\s+)?(.+?)$"#
            ),
            // "BCP: Compra con tarjeta S/89.90 RAPPI"
            try! NSRegularExpression(
                pattern: #"BCP:?\s*[Cc]ompra\s+con\s+tarjeta\s+S/?\s*([\d,.]+)\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"S/?\s*([\d,.]+)"#),
        currencySymbol: "S/",
        currency: .PEN
    )

    static let interbank = BankPattern(
        bank: .interbank,
        patterns: [
            // "Interbank: Compra con tu tarjeta S/89.90 RAPPI"
            try! NSRegularExpression(
                pattern: #"Interbank:?\s*[Cc]ompra\s+con\s+tu\s+tarjeta\s+S/?\s*([\d,.]+)\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"S/?\s*([\d,.]+)"#),
        currencySymbol: "S/",
        currency: .PEN
    )

    static let yape = BankPattern(
        bank: .yape,
        patterns: [
            // "Yape: Enviaste S/50.00 a Juan"
            try! NSRegularExpression(
                pattern: #"Yape:?\s*[Ee]nviaste\s+S/?\s*([\d,.]+)\s+a\s+(.+?)$"#
            ),
            // "Yape: Recibiste S/100.00 de Maria"
            try! NSRegularExpression(
                pattern: #"Yape:?\s*[Rr]ecibiste\s+S/?\s*([\d,.]+)\s+de\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"S/?\s*([\d,.]+)"#),
        currencySymbol: "S/",
        currency: .PEN
    )
}

// APPLE PAY PATTERNS

enum ApplePayPatterns {
    static let applePay = BankPattern(
        bank: .applePay,
        patterns: [
            // "Pagaste $150.00 MXN a Starbucks"
            try! NSRegularExpression(
                pattern: #"[Pp]agaste\s+\$?([\d,.]+)\s*(MXN|ARS|COP|CLP|USD)?\s+(?:a\s+)?(.+?)$"#
            ),
            // "Payment of $150.00 to Starbucks"
            try! NSRegularExpression(
                pattern: #"[Pp]ayment\s+of\s+\$?([\d,.]+)\s+to\s+(.+?)$"#
            ),
        ],
        amountRegex: try! NSRegularExpression(pattern: #"\$?([\d,.]+)"#),
        currencySymbol: "$",
        currency: .USD  // Default, overridden by explicit currency in text
    )
}
```

### 3.4 Parser Implementation

```swift
class NotificationParser {
    private let allPatterns: [BankPattern]
    private let merchantCategorizer: MerchantCategorizer

    init() {
        self.allPatterns = [
            // Mexico
            MexicoBankPatterns.bbva,
            MexicoBankPatterns.santander,
            MexicoBankPatterns.citibanamex,
            MexicoBankPatterns.banorte,
            // Argentina
            ArgentinaBankPatterns.mercadoPago,
            ArgentinaBankPatterns.galicia,
            // Colombia
            ColombiaBankPatterns.bancolombia,
            ColombiaBankPatterns.nequi,
            // Chile
            ChileBankPatterns.bancoEstado,
            ChileBankPatterns.falabella,
            // Peru
            PeruBankPatterns.bcp,
            PeruBankPatterns.interbank,
            PeruBankPatterns.yape,
            // Universal
            ApplePayPatterns.applePay,
        ]
        self.merchantCategorizer = MerchantCategorizer()
    }

    func parse(_ text: String) -> ParsedTransaction? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        for bankPattern in allPatterns {
            for regex in bankPattern.patterns {
                let range = NSRange(trimmed.startIndex..., in: trimmed)
                if let match = regex.firstMatch(in: trimmed, range: range) {
                    return extractTransaction(
                        from: match,
                        text: trimmed,
                        bankPattern: bankPattern
                    )
                }
            }
        }

        // No known pattern matched — try generic amount extraction
        return tryGenericParse(trimmed)
    }

    private func extractTransaction(
        from match: NSTextCheckingResult,
        text: String,
        bankPattern: BankPattern
    ) -> ParsedTransaction? {
        // Extract amount (group 1 in most patterns)
        guard match.numberOfRanges >= 2,
              let amountRange = Range(match.range(at: 1), in: text) else {
            return nil
        }

        let amountString = String(text[amountRange])
        guard let amount = parseAmount(amountString, currency: bankPattern.currency) else {
            return nil
        }

        // Extract merchant (last capture group)
        var merchant = "Unknown"
        let lastGroup = match.numberOfRanges - 1
        if lastGroup >= 2, let merchantRange = Range(match.range(at: lastGroup), in: text) {
            merchant = String(text[merchantRange]).trimmingCharacters(in: .whitespaces)
        }

        // Determine transaction type from keywords
        let type = detectTransactionType(text)

        // Categorize merchant
        let category = merchantCategorizer.categorize(merchant)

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

    private func parseAmount(_ string: String, currency: SupportedCurrency) -> Decimal? {
        var cleaned = string

        switch currency {
        case .ARS, .BRL:
            // Argentina/Brazil: 15.000,50 → 15000.50
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
        case .COP, .CLP:
            // Colombia/Chile: 15.000 or 15,000 → 15000 (no decimals usually)
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: "")
        default:
            // Mexico/Peru/USD: 1,250.00 → 1250.00
            cleaned = cleaned.replacingOccurrences(of: ",", with: "")
        }

        return Decimal(string: cleaned)
    }

    private func detectTransactionType(_ text: String) -> TransactionType {
        let lower = text.lowercased()
        let incomeKeywords = ["recibiste", "abono", "deposito", "nomina", "salary", "ingreso"]
        let transferKeywords = ["transferencia", "enviaste", "transfer"]

        if incomeKeywords.contains(where: { lower.contains($0) }) {
            return .income
        } else if transferKeywords.contains(where: { lower.contains($0) }) {
            return .transfer
        }
        return .expense
    }

    private func tryGenericParse(_ text: String) -> ParsedTransaction? {
        // Generic fallback: try to find any monetary amount
        let amountPatterns = [
            (#"S/\s*([\d,.]+)"#, SupportedCurrency.PEN),
            (#"R\$\s*([\d.,]+)"#, SupportedCurrency.BRL),
            (#"\$\s*([\d,.]+)\s*MXN"#, SupportedCurrency.MXN),
            (#"\$\s*([\d,.]+)\s*COP"#, SupportedCurrency.COP),
            (#"\$\s*([\d,.]+)\s*CLP"#, SupportedCurrency.CLP),
            (#"\$\s*([\d,.]+)\s*ARS"#, SupportedCurrency.ARS),
            (#"\$\s*([\d,.]+)"#, SupportedCurrency.USD),  // Fallback
        ]

        for (pattern, currency) in amountPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let amountRange = Range(match.range(at: 1), in: text) {
                let amountStr = String(text[amountRange])
                if let amount = parseAmount(amountStr, currency: currency) {
                    return ParsedTransaction(
                        amount: amount,
                        currency: currency,
                        merchant: "Unknown",
                        bank: .unknown,
                        transactionType: detectTransactionType(text),
                        rawText: text,
                        confidence: 0.5,  // Low confidence for generic parse
                        suggestedCategory: .other,
                        date: Date()
                    )
                }
            }
        }

        return nil
    }
}
```

### 3.5 Merchant Categorizer

```swift
class MerchantCategorizer {
    private let categoryKeywords: [TransactionCategory: [String]] = [
        .groceries: [
            "oxxo", "walmart", "soriana", "chedraui", "aurrera",      // MX
            "exito", "jumbo", "carulla", "d1", "ara",                  // CO
            "coto", "dia", "carrefour", "disco",                       // AR
            "lider", "unimarc", "jumbo", "tottus",                     // CL
            "plaza vea", "metro", "tottus", "vivanda",                 // PE
            "supermarket", "supermercado", "mercado", "bodega",
        ],
        .restaurants: [
            "starbucks", "mcdonalds", "burger king", "subway",
            "rappi", "uber eats", "didi food", "pedidosya",
            "ifood", "cornershop",
            "restaurante", "restaurant", "cafe", "pizza",
        ],
        .transport: [
            "uber", "didi", "cabify", "beat", "indriver",
            "gasolinera", "pemex", "ypf", "copec", "primax",
            "estacionamiento", "peaje", "tag",
        ],
        .entertainment: [
            "netflix", "spotify", "disney", "hbo", "amazon prime",
            "cinepolis", "cinemex", "cinemark", "cine",
            "steam", "playstation", "xbox", "nintendo",
        ],
        .utilities: [
            "cfe", "telmex", "izzi", "totalplay",                     // MX
            "edesur", "edenor", "metrogas",                            // AR
            "enel", "claro", "movistar", "personal", "entel",
            "agua", "luz", "gas", "internet", "telefono",
        ],
        .shopping: [
            "liverpool", "palacio de hierro", "amazon", "mercadolibre",
            "falabella", "ripley", "paris",                            // CL
            "zara", "h&m", "nike", "adidas",
        ],
        .health: [
            "farmacia", "pharmacy", "hospital", "clinica",
            "doctor", "dentista", "laboratorio", "salud",
            "farmacias del ahorro", "san pablo", "similares",
        ],
        .education: [
            "universidad", "colegio", "escuela", "udemy",
            "coursera", "platzi", "domestika",
        ],
        .housing: [
            "renta", "alquiler", "hipoteca", "arriendo",
            "condominio", "mantenimiento",
        ],
    ]

    func categorize(_ merchant: String) -> TransactionCategory {
        let lower = merchant.lowercased()

        for (category, keywords) in categoryKeywords {
            if keywords.contains(where: { lower.contains($0) }) {
                return category
            }
        }

        return .other
    }
}
```

---

## 4. Currency Normalization

### Amount Parsing by Country

Each LATAM country has different number formatting conventions:

| Country | Example | Thousands Sep | Decimal Sep | Decimals |
|---------|---------|--------------|-------------|----------|
| Mexico | $1,250.00 | , | . | 2 |
| Argentina | $125.000,50 | . | , | 2 |
| Colombia | $125.000 | . | - | 0 |
| Chile | $1.250 | . | - | 0 |
| Peru | S/ 125.00 | , | . | 2 |
| Brazil | R$ 125.000,50 | . | , | 2 |
| USA | $125.00 | , | . | 2 |

### USD Normalization

All amounts are also stored as `amount_usd` for cross-currency comparison:

```swift
class CurrencyNormalizer {
    private var exchangeRates: [SupportedCurrency: Decimal] = [:]

    func normalizeToUSD(amount: Decimal, currency: SupportedCurrency) -> Decimal {
        guard let rate = exchangeRates[currency] else {
            return amount  // Assume USD if no rate available
        }
        return amount * rate
    }

    func updateRates(_ rates: [String: Decimal]) {
        for (code, rate) in rates {
            if let currency = SupportedCurrency(rawValue: code) {
                exchangeRates[currency] = rate
            }
        }
    }
}
```

---

## 5. Backend Parse Endpoint

When the local parser has low confidence (< 0.8), it falls back to the backend Claude API:

```python
# routers/transactions.py (new endpoint)

@router.post("/api/v1/transactions/parse")
async def parse_notification(
    request: ParseNotificationRequest,
    current_user: User = Depends(get_current_user)
):
    """Parse a bank notification text into a structured transaction."""

    # Try regex-based parsing first (fast, no API cost)
    result = notification_parser.parse(request.text)

    if result and result.confidence >= 0.8:
        return ParseNotificationResponse(
            transaction=result,
            method="regex",
            confidence=result.confidence
        )

    # Fall back to Claude API for ambiguous cases
    response = anthropic_client.messages.create(
        model="claude-sonnet-4-5-20250929",
        max_tokens=256,
        system="""Extract transaction details from this bank notification text.
Return JSON with: amount (number), currency (MXN/ARS/COP/CLP/PEN/USD/BRL),
merchant (string), bank (string), type (expense/income/transfer),
category (groceries/transport/restaurants/entertainment/utilities/
transfer/salary/shopping/health/education/housing/savings/other).
Return null if the text is not a financial notification.""",
        messages=[{"role": "user", "content": request.text}]
    )

    parsed = json.loads(response.content[0].text)

    if parsed is None:
        raise HTTPException(400, "Could not parse notification text")

    return ParseNotificationResponse(
        transaction=parsed,
        method="ai",
        confidence=0.85
    )
```

---

## 6. Testing Strategy for Parser

### Unit Tests

The parser must have near-100% test coverage with real notification strings:

```swift
// Tests/NotificationParserTests.swift

final class NotificationParserTests: XCTestCase {
    let parser = NotificationParser()

    // MARK: - Mexico

    func testBBVAMexicoCompra() {
        let text = "BBVA: Compra por $350.00 MXN en OXXO. Saldo disponible: $12,450.00"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 350.00)
        XCTAssertEqual(result?.currency, .MXN)
        XCTAssertEqual(result?.merchant, "OXXO")
        XCTAssertEqual(result?.bank, .bbvaMexico)
        XCTAssertEqual(result?.transactionType, .expense)
        XCTAssertEqual(result?.suggestedCategory, .groceries)
        XCTAssertGreaterThanOrEqual(result?.confidence ?? 0, 0.8)
    }

    func testSantanderMexicoCargo() {
        let text = "Santander: Cargo $1,200.00 AMAZON*MKTPLACE"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 1200.00)
        XCTAssertEqual(result?.currency, .MXN)
        XCTAssertEqual(result?.merchant, "AMAZON*MKTPLACE")
        XCTAssertEqual(result?.suggestedCategory, .shopping)
    }

    func testCitibanamexTDC() {
        let text = "Citibanamex: Cargo en tu TDC por $500.00 en UBER EATS"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 500.00)
        XCTAssertEqual(result?.merchant, "UBER EATS")
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    // MARK: - Argentina

    func testMercadoPagoPago() {
        let text = "Mercado Pago: Pagaste $2,500 en Rappi"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 2500)
        XCTAssertEqual(result?.currency, .ARS)
        XCTAssertEqual(result?.merchant, "Rappi")
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    func testGaliciaConsumo() {
        let text = "Banco Galicia: Consumo de $15,000 en YPF con tu Visa terminada en 4532"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 15000)
        XCTAssertEqual(result?.currency, .ARS)
        XCTAssertEqual(result?.merchant, "YPF")
        XCTAssertEqual(result?.suggestedCategory, .transport)
    }

    // MARK: - Colombia

    func testBancolombiaCompra() {
        let text = "Bancolombia: Compra aprobada por $45,000 COP en EXITO"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 45000)
        XCTAssertEqual(result?.currency, .COP)
        XCTAssertEqual(result?.merchant, "EXITO")
        XCTAssertEqual(result?.suggestedCategory, .groceries)
    }

    func testNequiEnvio() {
        let text = "Nequi: Enviaste $50,000 a Juan Garcia"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 50000)
        XCTAssertEqual(result?.currency, .COP)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    // MARK: - Chile

    func testBancoEstadoCompra() {
        let text = "BancoEstado: Compra $25.990 CLP Falabella"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 25990)
        XCTAssertEqual(result?.currency, .CLP)
        XCTAssertEqual(result?.merchant, "Falabella")
        XCTAssertEqual(result?.suggestedCategory, .shopping)
    }

    // MARK: - Peru

    func testBCPOperacion() {
        let text = "BCP: Operacion realizada S/150.00 en TOTTUS"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 150.00)
        XCTAssertEqual(result?.currency, .PEN)
        XCTAssertEqual(result?.merchant, "TOTTUS")
        XCTAssertEqual(result?.suggestedCategory, .groceries)
    }

    func testYapeEnvio() {
        let text = "Yape: Enviaste S/50.00 a Juan"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 50.00)
        XCTAssertEqual(result?.currency, .PEN)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    // MARK: - Apple Pay

    func testApplePaySpanish() {
        let text = "Pagaste $150.00 MXN a Starbucks"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 150.00)
        XCTAssertEqual(result?.merchant, "Starbucks")
    }

    // MARK: - Edge cases

    func testUnknownFormat() {
        let text = "Hello, this is not a bank notification"
        let result = parser.parse(text)
        XCTAssertNil(result)
    }

    func testEmptyString() {
        let result = parser.parse("")
        XCTAssertNil(result)
    }
}
```

### Test Data Seed Script

A Python script (`scripts/seed_test_data.py`) will generate 200+ test transactions covering all supported banks and countries. See the scripts directory for implementation.

---

## 7. Onboarding Flow for Notification Setup

### Step-by-step wizard in the app:

```
Screen 1: "Captura automatica de gastos"
  - Explain the value proposition
  - "Finanzas puede guardar tus gastos automaticamente
     cuando tu banco te envia una notificacion"

Screen 2: "Selecciona tus bancos"
  - Show list of supported banks for user's country
  - User checks which banks they use
  - For each selected bank, show the bank's app icon

Screen 3: "Configura la automatizacion" (per bank)
  - Visual step-by-step guide with screenshots:
    1. Abre la app "Atajos" (Shortcuts)
    2. Toca "Automatizacion" → "+"
    3. Busca "Notificacion"
    4. Selecciona [Bank App Name]
    5. Toca "Siguiente" → "Agregar accion"
    6. Busca "Finanzas" → "Guardar transaccion"
    7. Toca "Listo"
  - Button: "Abrir Atajos" (deep link to Shortcuts app)

Screen 4: "Metodo alternativo: Email"
  - "Tambien podemos leer tus alertas bancarias por email"
  - "Conecta tu cuenta de Gmail para sincronizar automaticamente"
  - Button: "Conectar Gmail" (Google OAuth flow)

Screen 5: "Listo!"
  - Confirmation screen
  - "Tus gastos se guardaran automaticamente"
  - Button: "Ir al dashboard"
```
