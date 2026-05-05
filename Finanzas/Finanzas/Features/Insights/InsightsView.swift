import SwiftUI
import SwiftData

struct InsightsView: View {
    @State private var viewModel = InsightsViewModel()
    @Query(sort: \Transaction.date, order: .reverse)
    private var transactions: [Transaction]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Quick insights cards
                    quickInsights

                    // AI Chat section (Premium)
                    aiChatSection
                }
                .padding()
            }
            .navigationTitle(String(localized: "Analisis"))
            .onAppear {
                viewModel.analyzeTransactions(transactions)
            }
        }
    }

    private var quickInsights: some View {
        VStack(spacing: 12) {
            if let topCategory = viewModel.topSpendingCategory {
                InsightCard(
                    icon: "chart.bar.fill",
                    title: String(localized: "Mayor gasto"),
                    description: String(localized: "Tu mayor gasto este mes es en \(topCategory.displayName)")
                )
            }

            if viewModel.transactionCount > 0 {
                InsightCard(
                    icon: "number",
                    title: String(localized: "Movimientos"),
                    description: String(localized: "\(viewModel.transactionCount) movimientos este mes")
                )
            }

            if let avgDaily = viewModel.averageDailySpend {
                InsightCard(
                    icon: "calendar",
                    title: String(localized: "Promedio diario"),
                    description: String(localized: "Gastas aproximadamente \(avgDaily) por dia")
                )
            }
        }
    }

    private var aiChatSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                Text(String(localized: "Asistente financiero"))
                    .font(.headline)
                Spacer()
                Text("Premium")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.tint.opacity(0.15))
                    .clipShape(Capsule())
            }

            Text(String(localized: "Preguntale a la IA sobre tus finanzas en lenguaje natural"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            NavigationLink {
                AIChatView()
            } label: {
                Text(String(localized: "Iniciar conversacion"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.tint)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct InsightCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

@Observable
final class InsightsViewModel {
    var topSpendingCategory: TransactionCategory?
    var transactionCount = 0
    var averageDailySpend: String?

    func analyzeTransactions(_ transactions: [Transaction]) {
        let now = Date()
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: now)
        let currentYear = calendar.component(.year, from: now)

        let monthTransactions = transactions.filter { t in
            let comps = calendar.dateComponents([.month, .year], from: t.date)
            return comps.month == currentMonth && comps.year == currentYear
        }

        transactionCount = monthTransactions.count

        // Top category
        let expenses = monthTransactions.filter { $0.transactionType == .expense }
        var categoryTotals: [TransactionCategory: Decimal] = [:]
        for t in expenses {
            categoryTotals[t.category, default: 0] += t.amount
        }
        topSpendingCategory = categoryTotals.max(by: {
            NSDecimalNumber(decimal: $0.value).doubleValue < NSDecimalNumber(decimal: $1.value).doubleValue
        })?.key

        // Average daily
        let totalExpense = expenses.reduce(Decimal.zero) { $0 + $1.amount }
        let dayOfMonth = calendar.component(.day, from: now)
        if dayOfMonth > 0 && !expenses.isEmpty {
            let avg = totalExpense / Decimal(dayOfMonth)
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 0
            averageDailySpend = formatter.string(from: NSDecimalNumber(decimal: avg))
        }
    }
}
