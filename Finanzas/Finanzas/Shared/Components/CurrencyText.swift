import SwiftUI

struct CurrencyText: View {
    let amount: Decimal
    let currency: SupportedCurrency
    var showSign: Bool = false
    var isExpense: Bool = false

    var body: some View {
        Text(formatted)
            .foregroundStyle(isExpense ? .red : .primary)
    }

    private var formatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = currency.locale
        formatter.maximumFractionDigits = currency.decimalPlaces
        formatter.minimumFractionDigits = currency.decimalPlaces

        // Override currency symbol for specific currencies
        switch currency {
        case .PEN:
            formatter.currencySymbol = "S/ "
        case .BRL:
            formatter.currencySymbol = "R$ "
        default:
            formatter.currencySymbol = "$ "
        }

        let number = NSDecimalNumber(decimal: amount)
        let prefix = showSign && !isExpense ? "+" : (isExpense ? "-" : "")

        return prefix + (formatter.string(from: number) ?? "\(currency.symbol)\(amount)")
    }
}

struct CategoryIcon: View {
    let category: TransactionCategory
    var size: CGFloat = 32

    var body: some View {
        Image(systemName: category.systemImage)
            .font(.system(size: size * 0.5))
            .frame(width: size, height: size)
            .background(categoryColor.opacity(0.15))
            .foregroundStyle(categoryColor)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.25))
    }

    private var categoryColor: Color {
        switch category.color {
        case "green": return .green
        case "blue": return .blue
        case "orange": return .orange
        case "purple": return .purple
        case "yellow": return .yellow
        case "gray": return .gray
        case "mint": return .mint
        case "pink": return .pink
        case "red": return .red
        case "indigo": return .indigo
        case "brown": return .brown
        case "teal": return .teal
        default: return .secondary
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        CurrencyText(amount: 1250.00, currency: .MXN)
        CurrencyText(amount: 125000, currency: .ARS)
        CurrencyText(amount: 45000, currency: .COP)
        CurrencyText(amount: 25990, currency: .CLP)
        CurrencyText(amount: 150.00, currency: .PEN)
        CurrencyText(amount: 150.00, currency: .BRL)

        HStack {
            ForEach(TransactionCategory.allCases) { cat in
                CategoryIcon(category: cat, size: 28)
            }
        }
    }
}
