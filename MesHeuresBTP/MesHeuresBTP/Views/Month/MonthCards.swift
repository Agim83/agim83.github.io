import SwiftUI

/// Heures normales, supplémentaires et total.
struct MonthHoursCard: View {
    let summary: PaySummary

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Heures", systemImage: "clock")
                .font(.headline)
            HStack(alignment: .top) {
                StatView(title: "Normales", value: Format.duration(minutes: summary.regularMinutes))
                StatView(
                    title: "Supplémentaires",
                    value: Format.duration(minutes: summary.overtimeMinutes),
                    tint: summary.overtimeMinutes > 0 ? .accentColor : .primary
                )
                StatView(
                    title: "Total",
                    value: Format.duration(minutes: summary.totalMinutes),
                    detail: "\(summary.workedDays) \(summary.workedDays > 1 ? "jours" : "jour")"
                )
            }
        }
        .card()
    }
}

/// Paniers repas et répartition des zones de déplacement.
struct MonthAllowancesCard: View {
    let summary: PaySummary
    let settings: PaySettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Paniers et déplacements", systemImage: "car")
                .font(.headline)

            AllowanceRow(
                title: "Paniers repas",
                count: summary.mealCount,
                amount: settings.showsAmounts ? summary.mealAmount : nil
            ) {
                MealBadge(isActive: summary.mealCount > 0)
            }

            Divider()

            ForEach(TravelZone.paid) { zone in
                let count = summary.count(for: zone)
                AllowanceRow(
                    title: zone.name,
                    count: count,
                    amount: settings.showsAmounts
                        ? Double(count) * settings.rate(forZone: zone.rawValue) : nil
                ) {
                    ZoneBadge(zone: zone.rawValue)
                }
                .opacity(count > 0 ? 1 : 0.45)
            }

            Divider()

            AllowanceRow(
                title: "Total zones",
                count: summary.zoneDays,
                amount: settings.showsAmounts ? summary.zoneAmount : nil
            ) {
                EmptyView()
            }
            .fontWeight(.semibold)
        }
        .card()
    }
}

/// Ligne « badge, libellé, nombre, montant » aux colonnes alignées.
private struct AllowanceRow<Badge: View>: View {
    let title: String
    let count: Int
    let amount: Double?
    @ViewBuilder let badge: Badge

    var body: some View {
        HStack(spacing: 10) {
            badge.accessibilityHidden(true)
            Text(title)
            Spacer()
            Text("\(count) ×")
            if let amount {
                Text(Format.euros(amount))
                    .frame(minWidth: 92, alignment: .trailing)
            }
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}

/// Estimation financière du mois.
struct MonthEstimateCard: View {
    let summary: PaySummary
    let settings: PaySettings

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Estimation", systemImage: "eurosign.circle")
                .font(.headline)
            line("Heures", summary.hoursPay)
            line("Paniers repas", summary.mealAmount)
            line("Primes de zone", summary.zoneAmount)
            Divider()
            line("Total", summary.totalAmount)
                .font(.title3.weight(.bold))
            if settings.hourlyRate == 0 {
                Text("Taux horaire non renseigné : les heures ne sont pas valorisées.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private func line(_ title: String, _ amount: Double) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(Format.euros(amount)).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Partage du récapitulatif en texte ou en fichier CSV.
struct MonthExportCard: View {
    let report: MonthReport

    var body: some View {
        VStack(spacing: 10) {
            ShareLink(item: report.text, subject: Text(report.title)) {
                Label("Exporter le mois", systemImage: "square.and.arrow.up")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color.accentFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            ShareLink(
                item: MonthCSVFile(report: report),
                subject: Text(report.title),
                preview: SharePreview(report.csvFileName, image: Image(systemName: "tablecells"))
            ) {
                Label("Fichier CSV (Excel, Numbers)", systemImage: "tablecells")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Text("« Exporter le mois » envoie un texte prêt pour WhatsApp, SMS ou e-mail.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card()
    }
}
