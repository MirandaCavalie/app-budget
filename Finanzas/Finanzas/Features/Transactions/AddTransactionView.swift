import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var amount = ""
    @State private var merchantName = ""
    @State private var category: TransactionCategory = .other
    @State private var transactionType: TransactionType = .expense
    @State private var currency: SupportedCurrency = .MXN
    @State private var date = Date()
    @State private var bank = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "Monto")) {
                    HStack {
                        Text(currency.symbol)
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                    }

                    Picker(String(localized: "Moneda"), selection: $currency) {
                        ForEach(SupportedCurrency.allCases) { cur in
                            Text("\(cur.rawValue) (\(cur.symbol))").tag(cur)
                        }
                    }

                    Picker(String(localized: "Tipo"), selection: $transactionType) {
                        Text(String(localized: "Gasto")).tag(TransactionType.expense)
                        Text(String(localized: "Ingreso")).tag(TransactionType.income)
                        Text(String(localized: "Transferencia")).tag(TransactionType.transfer)
                    }
                    .pickerStyle(.segmented)
                }

                Section(String(localized: "Detalles")) {
                    TextField(String(localized: "Comercio o descripcion"), text: $merchantName)

                    Picker(String(localized: "Categoria"), selection: $category) {
                        ForEach(TransactionCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.systemImage)
                                .tag(cat)
                        }
                    }

                    DatePicker(String(localized: "Fecha"), selection: $date, displayedComponents: .date)

                    TextField(String(localized: "Banco (opcional)"), text: $bank)
                }
            }
            .navigationTitle(String(localized: "Nuevo movimiento"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancelar")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Guardar")) {
                        save()
                    }
                    .disabled(amount.isEmpty || merchantName.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let decimalAmount = Decimal(string: amount.replacingOccurrences(of: ",", with: ".")) else {
            return
        }

        let transaction = Transaction(
            amount: decimalAmount,
            currency: currency,
            merchantName: merchantName,
            category: category,
            bank: bank.isEmpty ? nil : bank,
            transactionType: transactionType,
            source: .manual,
            date: date
        )

        modelContext.insert(transaction)
        dismiss()
    }
}
