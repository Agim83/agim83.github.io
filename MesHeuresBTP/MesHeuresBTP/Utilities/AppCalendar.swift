import Foundation

/// Calendrier unique de l'application.
///
/// Les dates sont « flottantes » : le 12 octobre à 08:00 est toujours enregistré comme
/// 08:00 dans un fuseau fixe (GMT), quel que soit le fuseau réel de l'iPhone. Un voyage au
/// Portugal ou le passage à l'heure d'été ne décale donc jamais une journée déjà saisie.
/// Seul `today` consulte l'horloge réelle du téléphone.
enum AppCalendar {
    static let locale = Locale(identifier: "fr_FR")
    static let timeZone = TimeZone(secondsFromGMT: 0) ?? .current

    /// Semaines ISO 8601 : du lundi au dimanche, la semaine 1 contient le premier jeudi.
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = timeZone
        calendar.firstWeekday = 2
        calendar.minimumDaysInFirstWeek = 4
        return calendar
    }()

    // MARK: Jours

    /// Aujourd'hui (à minuit) d'après l'horloge et le fuseau du téléphone.
    static func today(now: Date = Date(), deviceTimeZone: TimeZone = .autoupdatingCurrent) -> Date {
        var deviceCalendar = Calendar(identifier: .gregorian)
        deviceCalendar.timeZone = deviceTimeZone
        let components = deviceCalendar.dateComponents([.year, .month, .day], from: now)
        return calendar.date(from: components) ?? startOfDay(now)
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func adding(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    // MARK: Heures

    /// Nombre de minutes écoulées depuis minuit (08:30 → 510).
    static func minutesFromMidnight(_ date: Date) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    /// Place une heure, exprimée en minutes depuis minuit, sur un jour donné.
    static func time(minutesFromMidnight minutes: Int, on day: Date) -> Date {
        calendar.date(byAdding: .minute, value: minutes, to: startOfDay(day)) ?? day
    }

    // MARK: Semaines

    static func startOfWeek(_ date: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? startOfDay(date)
    }

    static func adding(weeks: Int, to date: Date) -> Date {
        adding(days: 7 * weeks, to: date)
    }

    static func weekRange(containing date: Date) -> Range<Date> {
        let start = startOfWeek(date)
        return start..<adding(days: 7, to: start)
    }

    /// Les 7 jours de la semaine, du lundi au dimanche.
    static func daysOfWeek(containing date: Date) -> [Date] {
        let start = startOfWeek(date)
        return (0..<7).map { adding(days: $0, to: start) }
    }

    // MARK: Mois

    static func startOfMonth(_ date: Date) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? startOfDay(date)
    }

    static func adding(months: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: months, to: date) ?? date
    }

    static func monthRange(containing date: Date) -> Range<Date> {
        let start = startOfMonth(date)
        return start..<adding(months: 1, to: start)
    }

    /// Semaines complètes qui recouvrent le mois : nécessaires pour calculer les heures
    /// supplémentaires des semaines à cheval sur deux mois.
    static func fullWeeksRange(coveringMonthOf date: Date) -> Range<Date> {
        let month = monthRange(containing: date)
        let lastDay = adding(days: -1, to: month.upperBound)
        return startOfWeek(month.lowerBound)..<weekRange(containing: lastDay).upperBound
    }
}
