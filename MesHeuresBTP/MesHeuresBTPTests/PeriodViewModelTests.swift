import Foundation
import Testing
@testable import MesHeuresBTP

@MainActor
struct PeriodViewModelTests {
    private let wednesday = date(2026, 10, 14)

    @Test func navigationEntreSemaines() {
        let viewModel = WeekViewModel(today: wednesday)
        #expect(viewModel.isCurrentWeek)
        viewModel.showNextWeek()
        #expect(viewModel.title == "Semaine 43 - Octobre 2026")
        #expect(!viewModel.isCurrentWeek)
        viewModel.showPreviousWeek()
        viewModel.showPreviousWeek()
        #expect(viewModel.title == "Semaine 41 - Octobre 2026")
        viewModel.showCurrentWeek()
        #expect(viewModel.isCurrentWeek)
    }

    @Test func septLignesAvecJoursDeRepos() {
        let viewModel = WeekViewModel(today: wednesday)
        let rows = viewModel.rows(for: [workDay(wednesday)], settings: PaySettings())
        #expect(rows.count == 7)
        #expect(rows.filter { $0.pay != nil }.map(\.date) == [wednesday])
        #expect(rows.filter(\.isToday).map(\.date) == [wednesday])
    }

    @Test func changementDeSemaineAuReveil() {
        let nextMonday = date(2026, 10, 19)

        let onCurrentWeek = WeekViewModel(today: wednesday)
        onCurrentWeek.refreshToday(nextMonday)
        #expect(onCurrentWeek.weekStart == nextMonday)

        let onOldWeek = WeekViewModel(today: wednesday)
        onOldWeek.showPreviousWeek()
        onOldWeek.refreshToday(nextMonday)
        #expect(onOldWeek.weekStart == date(2026, 10, 5))
    }

    @Test func navigationEntreMois() {
        let viewModel = MonthViewModel(today: date(2026, 12, 31))
        #expect(viewModel.title == "Décembre 2026")
        viewModel.showNextMonth()
        #expect(viewModel.title == "Janvier 2027")
        viewModel.showPreviousMonth()
        viewModel.showPreviousMonth()
        #expect(viewModel.title == "Novembre 2026")
        viewModel.showCurrentMonth()
        #expect(viewModel.isCurrentMonth)
        viewModel.refreshToday(date(2027, 1, 1))
        #expect(viewModel.title == "Janvier 2027")
    }
}
