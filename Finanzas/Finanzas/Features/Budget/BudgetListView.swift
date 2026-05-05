import SwiftUI
import SwiftData

struct BudgetListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var budgets: [Budget]
    @Query private var transactions: [Transaction]
    @State private var showingAddSheet = false

    private let budgetService = BudgetService.shared

    var body: some View {
        NavigationStack {
            List {
                if budgets.isEmpty {
                    ContentUnavailableView(
                        String(localized: "Sin presupuestos"),
                        systemImage: "chart.pie",
                        description: Text(String(localized: "Crea un presupuesto para controlar tus gastos por categoria"))
                    )
                } else {
                    ForEach(budgets) { budget in
                        BudgetRow(
                            budget: budget,
                            spent: budgetService.calculateSpent(for: budget, transactions: transactions),
                            percentage: budgetService.spentPercentage(for: budget, transactions: transactions)
                        )
                    }
                    .onDelete(perform: deleteBudgets)
                }
            }
            .navigationTitle(String(localized: "Presupuesto"))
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
                AddBudgetView()
            }
        }
    }

    private func deleteBudgets(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(budgets[index])
        }
    }
}

struct BudgetRow: View {
    let budget: Budget
    let spent: Decimal
    let percentage: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                CategoryIcon(category: budget.category)
                Text(budget.category.displayName)
                    .font(.headline)
                Spacer()
                VStack(alignment: .trailing) {
                    CurrencyText(amount: spent, currency: budget.currency)
                        .font(.subheadline.weight(.medium))
                    Text("/ \(budget.currency.symbol)\(budget.monthlyLimit)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: min(percentage / 100, 1.0))
                .tint(progressColor)

            Text("\(Int(percentage))% \(String(localized: "utilizado"))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var progressColor: Color {
        if percentage >= 100 { return .red }
        if percentage >= 80 { return .orange }
        if percentage >= 50 { return .yellow }
        return .green
    }
}

struct AddBudgetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var category: TransactionCategory = .groceries
    @State private var monthlyLimit = ""
    @State private var currency: SupportedCurrency = .MXN

    var body: some View {
        NavigationStack {
            Form {
                Picker(String(localized: "Categoria"), selection: $category) {
                    ForEach(TransactionCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.systemImage).tag(cat)
                    }
                }

                HStack {
                    Text(currency.symbol)
                        .foregroundStyle(.secondary)
                    TextField(String(localized: "Limite mensual"), text: $monthlyLimit)
                        .keyboardType(.decimalPad)
                }

                Picker(String(localized: "Moneda"), selection: $currency) {
                    ForEach(SupportedCurrency.allCases) { cur in
                        Text(cur.rawValue).tag(cur)
                    }
                }
            }
            .navigationTitle(String(localized: "Nuevo presupuesto"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancelar")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Guardar")) { save() }
                        .disabled(monthlyLimit.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let limit = Decimal(string: monthlyLimit.replacingOccurrences(of: ",", with: ".")) else {
            return
        }

        let now = Date()
        let month = Calendar.current.component(.month, from: now)
        let year = Calendar.current.component(.year, from: now)

        let budget = Budget(
            category: category,
            monthlyLimit: limit,
            currency: currency,
            month: month,
            year: year
        )

        modelContext.insert(budget)
        dismiss()
    }
}
