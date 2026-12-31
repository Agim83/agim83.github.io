import Foundation

/// Récapitulatif d'un mois, prêt à être affiché ou envoyé (texte ou CSV).
struct MonthReport: Sendable {
    let month: Date
    let days: [DayPay]
    let summary: PaySummary
    let settings: PaySettings

    /// - Parameter workDays: les journées des semaines entières qui recouvrent le mois.
    init(month: Date, workDays: [WorkDay], settings: PaySettings) {
        self.month = AppCalendar.startOfMonth(month)
        self.settings = settings
        days = PayCalculator.payByDay(
            for: workDays, in: AppCalendar.monthRange(containing: month), settings: settings)
        summary = PaySummary(days: days)
    }

    var isEmpty: Bool { days.isEmpty }
    var title: String { "Relevé d'heures - \(Format.month(month))" }

    // MARK: Texte (WhatsApp, SMS, e-mail)

    var text: String {
        ([title, ""] + totalLines + ["", "DÉTAIL"] + days.map(detailLine)).joined(separator: "\n")
    }

    private var totalLines: [String] {
        var lines = [
            "Jours travaillés : \(summary.workedDays)",
            "Heures normales : \(Format.duration(minutes: summary.regularMinutes))",
            "Heures sup. : \(Format.duration(minutes: summary.overtimeMinutes))",
            "Total heures : \(Format.duration(minutes: summary.totalMinutes))",
            "Paniers repas : \(summary.mealCount)" + amountSuffix(summary.mealAmount),
        ]

        if summary.zoneDays == 0 {
            lines.append("Déplacements : aucun")
        } else {
            lines.append("Déplacements : \(summary.zoneDays)" + amountSuffix(summary.zoneAmount))
            for zone in TravelZone.paid where summary.count(for: zone) > 0 {
                let count = summary.count(for: zone)
                let amount = Double(count) * settings.rate(forZone: zone.rawValue)
                lines.append("- \(zone.name) : \(count)" + amountSuffix(amount))
            }
        }

        if settings.showsAmounts {
            lines.append("Estimation totale : \(Format.euros(summary.totalAmount))")
        }
        return lines
    }

    private func amountSuffix(_ amount: Double) -> String {
        settings.showsAmounts ? " (\(Format.euros(amount)))" : ""
    }

    private func detailLine(_ pay: DayPay) -> String {
        let day = pay.day
        var parts = [
            "\(Format.shortDay(day.date)) : \(Format.duration(minutes: day.workedMinutes))",
            "\(Format.time(day.startTime))-\(Format.time(day.endTime))",
        ]
        if day.breakDurationMinutes > 0 {
            parts.append("pause \(Format.duration(minutes: day.breakDurationMinutes))")
        }
        if day.hasMealAllowance { parts.append("panier") }
        if day.travelZone > 0 { parts.append("Z\(day.travelZone)") }
        if !day.notes.isEmpty {
            parts.append(day.notes.replacingOccurrences(of: "\n", with: " "))
        }
        return parts.joined(separator: " | ")
    }

    // MARK: CSV (Excel, Numbers)

    var csvFileName: String {
        let components = AppCalendar.calendar.dateComponents([.year, .month], from: month)
        let monthNumber = components.month ?? 0
        return "MesHeures_\(components.year ?? 0)-\(monthNumber < 10 ? "0" : "")\(monthNumber).csv"
    }

    /// CSV au format français : point-virgule entre les colonnes, virgule décimale.
    var csv: String {
        var header = [
            "Date", "Jour", "Début", "Fin", "Pause (min)", "Heures", "Heures normales",
            "Heures sup.", "Panier", "Zone", "Chantier / remarque",
        ]
        var totals = [
            "TOTAL", "", "", "", "",
            Format.decimalHours(minutes: summary.totalMinutes),
            Format.decimalHours(minutes: summary.regularMinutes),
            Format.decimalHours(minutes: summary.overtimeMinutes),
            "\(summary.mealCount)", "", "",
        ]
        if settings.showsAmounts {
            header += ["Montant heures (€)", "Montant panier (€)", "Montant zone (€)", "Total (€)"]
            totals += [summary.hoursPay, summary.mealAmount, summary.zoneAmount, summary.totalAmount]
                .map(Format.decimal)
        }

        let rows = [header] + days.map(csvRow) + [totals]
        return rows
            .map { $0.map(Self.csvField).joined(separator: ";") }
            .joined(separator: "\r\n") + "\r\n"
    }

    private func csvRow(_ pay: DayPay) -> [String] {
        let day = pay.day
        var row = [
            Format.numericDate(day.date),
            Format.shortDay(day.date),
            Format.time(day.startTime),
            Format.time(day.endTime),
            "\(day.breakDurationMinutes)",
            Format.decimalHours(minutes: day.workedMinutes),
            Format.decimalHours(minutes: pay.regularMinutes),
            Format.decimalHours(minutes: pay.overtimeMinutes),
            day.hasMealAllowance ? "1" : "0",
            "\(day.travelZone)",
            day.notes,
        ]
        if settings.showsAmounts {
            row += [pay.hoursPay, pay.mealAmount, pay.zoneAmount, pay.total].map(Format.decimal)
        }
        return row
    }

    /// Protège les champs contenant un séparateur, un guillemet ou un retour à la ligne.
    private static func csvField(_ value: String) -> String {
        guard value.contains(where: { $0 == ";" || $0 == "\"" || $0.isNewline }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
