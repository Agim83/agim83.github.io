import Foundation
import Observation

/// État de l'onglet « Semaine » : semaine affichée et journée en cours de modification.
@MainActor
@Observable
final class WeekViewModel {
    /// Journée ouverte dans la feuille de saisie.
    struct EditedDay: Identifiable {
        let date: Date
        var id: Date { date }
    }

    /// Une ligne de la liste ; `pay` est vide pour un jour de repos.
    struct DayRow: Identifiable {
        let date: Date
        let isToday: Bool
        let pay: DayPay?
        var id: Date { date }
    }

    private(set) var weekStart: Date
    private(set) var today: Date
    var editedDay: EditedDay?

    init(today: Date = AppCalendar.today()) {
        self.today = today
        weekStart = AppCalendar.startOfWeek(today)
    }

    var weekRange: Range<Date> { AppCalendar.weekRange(containing: weekStart) }
    var title: String { Format.week(weekStart) }
    var subtitle: String { Format.weekDays(weekStart) }
    var isCurrentWeek: Bool { weekRange.contains(today) }

    func showPreviousWeek() { weekStart = AppCalendar.adding(weeks: -1, to: weekStart) }
    func showNextWeek() { weekStart = AppCalendar.adding(weeks: 1, to: weekStart) }
    func showCurrentWeek() { weekStart = AppCalendar.startOfWeek(today) }

    func edit(_ date: Date) { editedDay = EditedDay(date: date) }

    /// Au retour dans l'app : si l'on était sur la semaine en cours, on passe à la nouvelle.
    func refreshToday(_ newToday: Date = AppCalendar.today()) {
        guard newToday != today else { return }
        let wasOnCurrentWeek = isCurrentWeek
        today = newToday
        if wasOnCurrentWeek { showCurrentWeek() }
    }

    func rows(for days: [WorkDay], settings: PaySettings) -> [DayRow] {
        let pays = PayCalculator.payByDay(for: days, in: weekRange, settings: settings)
        return AppCalendar.daysOfWeek(containing: weekStart).map { date in
            DayRow(date: date, isToday: date == today, pay: pays.first { $0.day.date == date })
        }
    }
}
