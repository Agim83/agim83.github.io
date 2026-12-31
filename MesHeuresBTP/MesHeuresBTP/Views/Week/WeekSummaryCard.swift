import SwiftUI

/// Résumé de la semaine : heures, heures sup., paniers, zones et estimation.
struct WeekSummaryCard: View {
    let summary: PaySummary
    let showsAmounts: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Total travaillé")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(Format.duration(minutes: summary.totalMinutes))
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .accessibilityIdentifier("total-semaine")
                }
                .accessibilityElement(children: .contain)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("Heures sup.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(Format.duration(minutes: summary.overtimeMinutes))
                        .font(.system(.title2, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(summary.overtimeMinutes > 0 ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                }
                .accessibilityElement(children: .combine)
            }

            Divider()

            HStack(alignment: .top) {
                StatView(title: "Paniers", value: "\(summary.mealCount)")
                if showsAmounts {
                    StatView(title: "Primes de zone", value: Format.euros(summary.zoneAmount))
                    StatView(title: "Estimation totale", value: Format.euros(summary.totalAmount))
                } else {
                    StatView(title: "Jours en zone", value: "\(summary.zoneDays)")
                }
            }
        }
        .card()
        .animation(.snappy, value: summary)
    }
}
