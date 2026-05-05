import SwiftUI
import SwiftData

struct TransactionListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = TransactionListViewModel()
    @State private var showingAddSheet = false

    @Query(sort: \Transaction.date, order: .reverse)
    private var allTransactions: [Transaction]

    var body: some View {
        NavigationStack {
            List {
                if filteredTransactions.isEmpty {
                    ContentUnavailableView(
                        String(localized: "Sin movimientos"),
                        systemImage: "tray",
                        description: Text(String(localized: "No hay movimientos con estos filtros"))
                    )
                } else {
                    ForEach(groupedByDate, id: \.date) { group in
                        Section(group.dateFormatted) {
                            ForEach(group.transactions) { transaction in
                                NavigationLink {
                                    TransactionDetailView(transaction: transaction)
                                } label: {
                                    TransactionRow(transaction: transaction)
                                }
                            }
                            .onDelete { offsets in
                                deleteTransactions(from: group.transactions, at: offsets)
                            }
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Movimientos"))
            .searchable(text: $viewModel.searchText, prompt: String(localized: "Buscar movimiento"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker(String(localized: "Categoria"), selection: $viewModel.selectedCategory) {
                            Text(String(localized: "Todas")).tag(nil as TransactionCategory?)
                            ForEach(TransactionCategory.allCases) { category in
                                Label(category.displayName, systemImage: category.systemImage)
                                    .tag(category as TransactionCategory?)
                            }
                        }
                    } label: {
                        Label(String(localized: "Filtrar"), systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddTransactionView()
            }
        }
    }

    private var filteredTransactions: [Transaction] {
        allTransactions.filter { transaction in
            let matchesSearch = viewModel.searchText.isEmpty ||
                transaction.merchantName.localizedCaseInsensitiveContains(viewModel.searchText) ||
                (transaction.bank?.localizedCaseInsensitiveContains(viewModel.searchText) ?? false)

            let matchesCategory = viewModel.selectedCategory == nil ||
                transaction.category == viewModel.selectedCategory

            return matchesSearch && matchesCategory
        }
    }

    private var groupedByDate: [TransactionGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            calendar.startOfDay(for: transaction.date)
        }

        return grouped
            .map { TransactionGroup(date: $0.key, transactions: $0.value) }
            .sorted { $0.date > $1.date }
    }

    private func deleteTransactions(from transactions: [Transaction], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(transactions[index])
        }
    }
}

struct TransactionGroup {
    let date: Date
    let transactions: [Transaction]

    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es")
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

@Observable
final class TransactionListViewModel {
    var searchText = ""
    var selectedCategory: TransactionCategory?
}
