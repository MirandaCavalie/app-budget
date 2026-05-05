import WidgetKit
import SwiftUI

struct DailySpendEntry: TimelineEntry {
    let date: Date
    let totalSpent: Decimal
    let currency: SupportedCurrency
    let budgetRemaining: Decimal?
    let transactionCount: Int
}

struct DailySpendProvider: TimelineProvider {
    func placeholder(in context: Context) -> DailySpendEntry {
        DailySpendEntry(
            date: Date(),
            totalSpent: 1250.00,
            currency: .MXN,
            budgetRemaining: 3750.00,
            transactionCount: 5
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (DailySpendEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DailySpendEntry>) -> Void) {
        // In production, read from shared App Group container
        let entry = DailySpendEntry(
            date: Date(),
            totalSpent: 0,
            currency: .MXN,
            budgetRemaining: nil,
            transactionCount: 0
        )

        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct DailySpendWidgetView: View {
    var entry: DailySpendEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hoy")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(formattedAmount)
                .font(.title2.bold())
                .minimumScaleFactor(0.6)

            Spacer()

            HStack {
                Image(systemName: "arrow.down.circle.fill")
                    .foregroundStyle(.red)
                Text("\(entry.transactionCount) gastos")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumWidget: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Gastos de hoy")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(formattedAmount)
                    .font(.title.bold())

                if let remaining = entry.budgetRemaining {
                    let formatter = NumberFormatter()
                    let _ = formatter.numberStyle = .currency
                    let remainingStr = formatter.string(from: NSDecimalNumber(decimal: remaining)) ?? ""
                    Text("Quedan \(remainingStr)")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            Spacer()

            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.tint)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = entry.currency.locale
        formatter.maximumFractionDigits = entry.currency.decimalPlaces
        return formatter.string(from: NSDecimalNumber(decimal: entry.totalSpent)) ?? "$0"
    }
}

@main
struct FinanzasWidget: Widget {
    let kind = "FinanzasDailySpend"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailySpendProvider()) { entry in
            DailySpendWidgetView(entry: entry)
        }
        .configurationDisplayName("Gastos del dia")
        .description("Ve cuanto has gastado hoy de un vistazo")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
