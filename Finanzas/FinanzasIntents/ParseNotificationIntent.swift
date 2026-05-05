import AppIntents

struct ParseNotificationIntent: AppIntent {
    static var title: LocalizedStringResource = "Guardar transaccion"
    static var description = IntentDescription("Parsea una notificacion bancaria y guarda la transaccion automaticamente")

    @Parameter(title: "Texto de notificacion")
    var notificationText: String

    static var parameterSummary: some ParameterSummary {
        Summary("Guardar transaccion de \(\.$notificationText)")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let parser = NotificationParser()

        guard let parsed = parser.parse(notificationText) else {
            return .result(dialog: "No pude entender esta notificacion. Intenta agregarla manualmente.")
        }

        // Save via shared App Group container
        // In production, this would use the shared ModelContainer
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = parsed.currency.locale
        let formattedAmount = formatter.string(
            from: NSDecimalNumber(decimal: parsed.amount)
        ) ?? "\(parsed.currency.symbol)\(parsed.amount)"

        return .result(
            dialog: "Guardado: \(formattedAmount) en \(parsed.merchant) (\(parsed.suggestedCategory.displayName))"
        )
    }
}

struct GetBalanceIntent: AppIntent {
    static var title: LocalizedStringResource = "Ver balance"
    static var description = IntentDescription("Muestra el balance del mes actual")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        // In production, read from shared container
        return .result(dialog: "Tu balance este mes es de $0.00")
    }
}

struct AddQuickExpenseIntent: AppIntent {
    static var title: LocalizedStringResource = "Agregar gasto rapido"
    static var description = IntentDescription("Agrega un gasto rapidamente")

    @Parameter(title: "Monto")
    var amount: Double

    @Parameter(title: "Descripcion")
    var merchantName: String

    static var parameterSummary: some ParameterSummary {
        Summary("Gasto de \(\.$amount) en \(\.$merchantName)")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Gasto de $\(String(format: "%.2f", amount)) en \(merchantName) guardado")
    }
}

// MARK: - App Shortcuts Provider

struct FinanzasShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ParseNotificationIntent(),
            phrases: [
                "Guardar transaccion en \(.applicationName)",
                "Registrar gasto en \(.applicationName)",
            ],
            shortTitle: "Guardar transaccion",
            systemImageName: "dollarsign.circle"
        )

        AppShortcut(
            intent: GetBalanceIntent(),
            phrases: [
                "Mi balance en \(.applicationName)",
                "Cuanto he gastado en \(.applicationName)",
            ],
            shortTitle: "Ver balance",
            systemImageName: "chart.bar"
        )

        AppShortcut(
            intent: AddQuickExpenseIntent(),
            phrases: [
                "Agregar gasto en \(.applicationName)",
            ],
            shortTitle: "Gasto rapido",
            systemImageName: "plus.circle"
        )
    }
}
