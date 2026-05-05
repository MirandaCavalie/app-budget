import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = DashboardViewModel()

    @Query(sort: \Transaction.date, order: .reverse)
    private var allTransactions: [Transaction]

    @Query private var budgets: [Budget]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    summaryCards
                    budgetAlerts
                    spendingChart
                    recentTransactions
                }
                .padding()
            }
            .navigationTitle(String(localized: "Inicio"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker(String(localized: "Mes"), selection: $viewModel.selectedMonth) {
                            ForEach(1...12, id: \.self) { month in
                                Text(viewModel.monthName(month)).tag(month)
                            }
                        }
                        Picker(String(localized: "Ano"), selection: $viewModel.selectedYear) {
                            ForEach(2024...2027, id: \.self) { year in
                                Text(String(year)).tag(year)
                            }
                        }
                    } label: {
                        Label(String(localized: "Filtrar"), systemImage: "calendar")
                    }
                }
            }
            .onAppear {
                viewModel.update(transactions: currentMonthTransactions, budgets: budgets)
            }
            .onChange(of: allTransactions.count) {
                viewModel.update(transactions: currentMonthTransactions, budgets: budgets)
            }
        }
    }

    private var currentMonthTransactions: [Transaction] {
        allTransactions.filter { transaction in
            let components = Calendar.current.dateComponents([.month, .year], from: transaction.date)
            return components.month == viewModel.selectedMonth &&
                   components.year == viewModel.selectedYear
        }
    }

    // MARK: - Summary Cards

    private var summaryCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                SummaryCard(
                    title: String(localized: "Ingresos"),
                    amount: viewModel.totalIncome,
                    currency: viewModel.currency,
                    color: .green
                )
                SummaryCard(
                    title: String(localized: "Gastos"),
                    amount: viewModel.totalExpenses,
                    currency: viewModel.currency,
                    color: .red
                )
            }
            SummaryCard(
                title: String(localized: "Balance"),
                amount: viewModel.netBalance,
                currency: viewModel.currency,
                color: viewModel.netBalance >= 0 ? .green : .red
            )
        }
    }

    // MARK: - Budget Alerts

    @ViewBuilder
    private var budgetAlerts: some View {
        let alerts = viewModel.budgetAlerts
        if !alerts.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(String(localized: "Alertas"))
                    .font(.headline)

                ForEach(alerts, id: \.category) { alert in
                    HStack {
                        CategoryIcon(category: alert.category, size: 28)
                        Text(alert.message)
                            .font(.subheadline)
                        Spacer()
                    }
                    .padding(10)
                    .background(alert.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }

    // MARK: - Spending Chart

    private var spendingChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "Gastos por categoria"))
                .font(.headline)

            if viewModel.categoryBreakdown.isEmpty {
                ContentUnavailableView(
                    String(localized: "Sin datos"),
                    systemImage: "chart.pie",
                    description: Text(String(localized: "Agrega transacciones para ver tus gastos"))
                )
                .frame(height: 200)
            } else {
                Chart(viewModel.categoryBreakdown, id: \.category) { item in
                    SectorMark(
                        angle: .value(item.category.displayName, item.amount),
                        innerRadius: .ratio(0.6)
                    )
                    .foregroundStyle(by: .value("Category", item.category.displayName))
                }
                .frame(height: 200)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Recent Transactions

    private var recentTransactions: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(String(localized: "Ultimos movimientos"))
                    .font(.headline)
                Spacer()
                NavigationLink(String(localized: "Ver todos")) {
                    TransactionListView()
                }
                .font(.subheadline)
            }

            if currentMonthTransactions.isEmpty {
                ContentUnavailableView(
                    String(localized: "Sin movimientos"),
                    systemImage: "tray",
                    description: Text(String(localized: "No hay movimientos este mes"))
                )
            } else {
                ForEach(currentMonthTransactions.prefix(5)) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SummaryCard: View {
    let title: String
    let amount: Decimal
    let currency: SupportedCurrency
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            CurrencyText(amount: amount, currency: currency)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            CategoryIcon(category: transaction.category)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.merchantName)
                    .font(.subheadline.weight(.medium))
                Text(transaction.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            CurrencyText(
                amount: transaction.amount,
                currency: transaction.currency,
                isExpense: transaction.transactionType == .expense
            )
            .font(.subheadline.weight(.medium))
        }
        .padding(.vertical, 4)
    }
}
