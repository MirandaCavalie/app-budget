import SwiftUI
import SwiftData

struct AccountsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var accounts: [Account]
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                if accounts.isEmpty {
                    ContentUnavailableView(
                        String(localized: "Sin cuentas"),
                        systemImage: "creditcard",
                        description: Text(String(localized: "Agrega tus cuentas y tarjetas"))
                    )
                } else {
                    ForEach(accounts) { account in
                        AccountRow(account: account)
                    }
                    .onDelete(perform: deleteAccounts)
                }
            }
            .navigationTitle(String(localized: "Cuentas"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddAccountView()
            }
        }
    }

    private func deleteAccounts(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(accounts[index])
        }
    }
}

struct AccountRow: View {
    let account: Account

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: account.accountType.systemImage)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(.subheadline.weight(.medium))
                if let bank = account.bank {
                    Text(bank)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            CurrencyText(amount: account.currentBalance, currency: account.currency)
                .font(.subheadline.weight(.medium))
        }
        .padding(.vertical, 4)
    }
}

struct AddAccountView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var bank = ""
    @State private var accountType: AccountType = .debit
    @State private var currency: SupportedCurrency = .MXN
    @State private var initialBalance = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField(String(localized: "Nombre de la cuenta"), text: $name)

                TextField(String(localized: "Banco (opcional)"), text: $bank)

                Picker(String(localized: "Tipo"), selection: $accountType) {
                    ForEach(AccountType.allCases) { type in
                        Label(type.displayName, systemImage: type.systemImage).tag(type)
                    }
                }

                Picker(String(localized: "Moneda"), selection: $currency) {
                    ForEach(SupportedCurrency.allCases) { cur in
                        Text("\(cur.rawValue) (\(cur.symbol))").tag(cur)
                    }
                }

                HStack {
                    Text(currency.symbol)
                        .foregroundStyle(.secondary)
                    TextField(String(localized: "Saldo inicial"), text: $initialBalance)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle(String(localized: "Nueva cuenta"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancelar")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Guardar")) { save() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }

    private func save() {
        let balance = Decimal(string: initialBalance.replacingOccurrences(of: ",", with: ".")) ?? 0

        let account = Account(
            name: name,
            bank: bank.isEmpty ? nil : bank,
            accountType: accountType,
            currency: currency,
            initialBalance: balance
        )

        modelContext.insert(account)
        dismiss()
    }
}
