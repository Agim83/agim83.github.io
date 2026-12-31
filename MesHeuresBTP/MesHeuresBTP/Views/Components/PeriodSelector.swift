import SwiftUI

/// Bandeau « < Semaine 42 - Octobre 2026 > », commun aux onglets Semaine et Mois.
struct PeriodSelector: View {
    let title: String
    var subtitle: String?
    let previousLabel: String
    let nextLabel: String
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            arrow("chevron.left", label: previousLabel, action: onPrevious)
            VStack(spacing: 2) {
                Text(title)
                    .font(.headline)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityIdentifier("periode")
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            arrow("chevron.right", label: nextLabel, action: onNext)
        }
    }

    private func arrow(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: 44, height: 44)
                .background(Color(.secondarySystemGroupedBackground), in: Circle())
        }
        .accessibilityLabel(label)
    }
}
