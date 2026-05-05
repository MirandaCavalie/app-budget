import SwiftUI

struct TransactionDetailView: View {
    @Bindable var transaction: Transaction
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false

    var body: some View {
        Form {
            Section(String(localized: "Monto")) {
                HStack {
                    CurrencyText(
                        amount: transaction.amount,
                        currency: transaction.currency,
                        isExpense: transaction.transactionType == .expense
                    )
                    .font(.title.bold())
                    Spacer()
                    Text(transaction.currency.rawValue)
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "Detalles")) {
                LabeledContent(String(localized: "Comercio")) {
                    TextField("", text: $transaction.merchantName)
                        .multilineTextAlignment(.trailing)
                }

                Picker(String(localized: "Categoria"), selection: Binding(
                    get: { transaction.category },
                    set: { transaction.categoryRaw = $0.rawValue }
                )) {
                    ForEach(TransactionCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.systemImage).tag(cat)
                    }
                }

                LabeledContent(String(localized: "Fecha")) {
                    Text(transaction.date, style: .date)
                }

                if let bank = transaction.bank {
                    LabeledContent(String(localized: "Banco"), value: bank)
                }

                LabeledContent(String(localized: "Tipo")) {
                    Text(typeDisplayName)
                }
            }

            Section(String(localized: "Origen")) {
                LabeledContent(String(localized: "Fuente"), value: sourceDisplayName)

                if let confidence = transaction.parseConfidence {
                    LabeledContent(String(localized: "Confianza del parser")) {
                        Text("\(Int(confidence * 100))%")
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label(String(localized: "Eliminar movimiento"), systemImage: "trash")
                }
            }
        }
        .navigationTitle(transaction.merchantName)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            String(localized: "Eliminar movimiento"),
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(String(localized: "Eliminar"), role: .destructive) {
                modelContext.delete(transaction)
                dismiss()
            }
        }
    }

    private var typeDisplayName: String {
        switch transaction.transactionType {
        case .expense: return String(localized: "Gasto")
        case .income: return String(localized: "Ingreso")
        case .transfer: return String(localized: "Transferencia")
        }
    }

    private var sourceDisplayName: String {
        switch transaction.source {
        case .manual: return String(localized: "Manual")
        case .notification: return String(localized: "Notificacion")
        case .emailSync: return String(localized: "Email")
        case .bankSync: return String(localized: "Banco")
        }
    }
}
