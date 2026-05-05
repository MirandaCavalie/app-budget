import Foundation

extension Decimal {
    func formatted(as currency: SupportedCurrency) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = currency.locale
        formatter.maximumFractionDigits = currency.decimalPlaces
        formatter.minimumFractionDigits = currency.decimalPlaces

        switch currency {
        case .PEN:
            formatter.currencySymbol = "S/ "
        case .BRL:
            formatter.currencySymbol = "R$ "
        default:
            formatter.currencySymbol = "$ "
        }

        return formatter.string(from: NSDecimalNumber(decimal: self)) ?? "\(currency.symbol)\(self)"
    }
}
