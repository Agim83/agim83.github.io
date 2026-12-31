import Foundation

/// Mise en forme française des durées, dates et montants.
enum Format {
    // MARK: Durées

    /// 2310 → « 38h30 »
    static func duration(minutes: Int) -> String {
        let remainder = minutes % 60
        return "\(minutes / 60)h\(remainder < 10 ? "0" : "")\(remainder)"
    }

    /// 2310 → « 38,50 » (heures décimales, pour le tableur)
    static func decimalHours(minutes: Int) -> String {
        decimal(Double(minutes) / 60)
    }

    // MARK: Nombres

    /// 11.5 → « 11,50 »
    static func decimal(_ value: Double) -> String {
        value.formatted(
            .number
                .precision(.fractionLength(2))
                .rounded(rule: .toNearestOrAwayFromZero)
                .grouping(.never)
                .locale(AppCalendar.locale)
        )
    }

    /// 11.5 → « 11,50 € ». Un demi-centime est arrondi au centime supérieur.
    static func euros(_ amount: Double) -> String {
        amount.formatted(
            .currency(code: "EUR")
                .rounded(rule: .toNearestOrAwayFromZero)
                .locale(AppCalendar.locale)
        )
    }

    /// Lit un nombre saisi au clavier, avec une virgule ou un point. Texte vide → 0,
    /// texte illisible ou négatif → `nil`.
    static func parseDecimal(_ text: String) -> Double? {
        let cleaned = text
            .filter { !$0.isWhitespace }
            .replacingOccurrences(of: ",", with: ".")
        guard !cleaned.isEmpty else { return 0 }
        guard let value = Double(cleaned), value.isFinite, value >= 0 else { return nil }
        return value
    }

    // MARK: Dates

    /// « 08:00 »
    static func time(_ date: Date) -> String {
        string(from: date, pattern: "HH:mm")
    }

    /// « Lun 12 »
    static func shortDay(_ date: Date) -> String {
        string(from: date, pattern: "EEE d").replacingOccurrences(of: ".", with: "").capitalizedFirst
    }

    /// « Lundi 12 »
    static func weekday(_ date: Date) -> String {
        string(from: date, pattern: "EEEE d").capitalizedFirst
    }

    /// « Lundi 12 octobre »
    static func longDay(_ date: Date) -> String {
        string(from: date, pattern: "EEEE d MMMM").capitalizedFirst
    }

    /// « 12/10/2026 »
    static func numericDate(_ date: Date) -> String {
        string(from: date, pattern: "dd/MM/yyyy")
    }

    /// « Octobre 2026 »
    static func month(_ date: Date) -> String {
        string(from: date, pattern: "LLLL yyyy").capitalizedFirst
    }

    /// « Semaine 42 - Octobre 2026 ». Une semaine à cheval sur deux mois porte le nom du mois
    /// de son jeudi, comme le veut la norme ISO 8601.
    static func week(_ date: Date) -> String {
        let monday = AppCalendar.startOfWeek(date)
        let number = AppCalendar.calendar.component(.weekOfYear, from: monday)
        return "Semaine \(number) - \(month(AppCalendar.adding(days: 3, to: monday)))"
    }

    /// « du 12 au 18 octobre » ou « du 28 septembre au 4 octobre »
    static func weekDays(_ date: Date) -> String {
        let monday = AppCalendar.startOfWeek(date)
        let sunday = AppCalendar.adding(days: 6, to: monday)
        let sameMonth = AppCalendar.startOfMonth(monday) == AppCalendar.startOfMonth(sunday)
        let first = string(from: monday, pattern: sameMonth ? "d" : "d MMMM")
        return "du \(first) au \(string(from: sunday, pattern: "d MMMM"))"
    }

    private static func string(from date: Date, pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = AppCalendar.locale
        formatter.calendar = AppCalendar.calendar
        formatter.timeZone = AppCalendar.timeZone
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}

private extension String {
    var capitalizedFirst: String {
        prefix(1).uppercased() + dropFirst()
    }
}
