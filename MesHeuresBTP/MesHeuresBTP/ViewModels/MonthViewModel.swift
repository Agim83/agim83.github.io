import Foundation
import Observation

/// État de l'onglet « Mois » : mois affiché.
@MainActor
@Observable
final class MonthViewModel {
    private(set) var monthStart: Date
    private(set) var today: Date

    init(today: Date = AppCalendar.today()) {
        self.today = today
        monthStart = AppCalendar.startOfMonth(today)
    }

    var title: String { Format.month(monthStart) }
    var isCurrentMonth: Bool { AppCalendar.monthRange(containing: monthStart).contains(today) }

    /// Journées à charger : les semaines entières, pour des heures supplémentaires exactes.
    var loadedRange: Range<Date> { AppCalendar.fullWeeksRange(coveringMonthOf: monthStart) }

    func showPreviousMonth() { monthStart = AppCalendar.adding(months: -1, to: monthStart) }
    func showNextMonth() { monthStart = AppCalendar.adding(months: 1, to: monthStart) }
    func showCurrentMonth() { monthStart = AppCalendar.startOfMonth(today) }

    func refreshToday(_ newToday: Date = AppCalendar.today()) {
        guard newToday != today else { return }
        let wasOnCurrentMonth = isCurrentMonth
        today = newToday
        if wasOnCurrentMonth { showCurrentMonth() }
    }

    func report(for days: [WorkDay], settings: PaySettings) -> MonthReport {
        MonthReport(month: monthStart, workDays: days, settings: settings)
    }
}
