import Foundation
import Testing
@testable import MesHeuresBTP

struct PayCalculatorTests {
    private let monday = date(2026, 10, 12)

    private func summary(
        _ days: [WorkDay], month: Bool = false, settings: PaySettings = PaySettings()
    ) -> PaySummary {
        let range = month
            ? AppCalendar.monthRange(containing: monday) : AppCalendar.weekRange(containing: monday)
        return PaySummary(days: PayCalculator.payByDay(for: days, in: range, settings: settings))
    }

    private func week(from start: Date, days count: Int, hours: Double) -> [WorkDay] {
        (0..<count).map { workDay(AppCalendar.adding(days: $0, to: start), from: 8, to: 9 + hours) }
    }

    // MARK: Durée d'une journée

    @Test func dureeNette() {
        #expect(workDay(monday).workedHours == 8)
        #expect(workDay(monday, from: 7.5, to: 16.75, pause: 45).workedHours == 8.5)
    }

    @Test func posteDeNuit() {
        let night = workDay(monday, from: 22, to: 6, pause: 30)
        #expect(night.workedHours == 7.5)
        #expect(night.endsNextDay)
    }

    @Test func dureeJamaisNegative() {
        let day = workDay(monday, from: 8, to: 8.5, pause: 60)
        #expect(day.workedHours == 0)
        #expect(day.breakExceedsPresence)
        #expect(workDay(monday, from: 8, to: 8, pause: 0).workedHours == 0)
    }

    // MARK: Heures supplémentaires

    @Test func semaineSansHeureSup() {
        let result = summary(week(from: monday, days: 5, hours: 7))
        #expect(result.regularMinutes == 35 * 60)
        #expect(result.overtimeMinutes == 0)
        #expect(result.hoursPay == 525)
        #expect(result.workedDays == 5)
    }

    @Test func majoration25Pourcent() {
        // 5 x 8 h = 40 h : 35 h normales + 5 h à +25 %.
        let result = summary(week(from: monday, days: 5, hours: 8))
        #expect(result.regularMinutes == 35 * 60)
        #expect(result.firstOvertimeMinutes == 5 * 60)
        #expect(result.secondOvertimeMinutes == 0)
        #expect(result.hoursPay == 618.75)
    }

    @Test func majoration50PourcentApres43Heures() {
        // 5 x 10 h = 50 h : 35 h + 8 h à 25 % + 7 h à 50 %.
        let result = summary(week(from: monday, days: 5, hours: 10))
        #expect(result.regularMinutes == 35 * 60)
        #expect(result.firstOvertimeMinutes == 8 * 60)
        #expect(result.secondOvertimeMinutes == 7 * 60)
        #expect(result.hoursPay == 832.5)
    }

    @Test func base39Heures() {
        var settings = PaySettings()
        settings.weeklyTargetHours = 39
        let result = summary(week(from: monday, days: 5, hours: 9), settings: settings)
        #expect(result.regularMinutes == 39 * 60)
        #expect(result.firstOvertimeMinutes == 4 * 60)
        #expect(result.secondOvertimeMinutes == 2 * 60)
    }

    @Test func sansMajoration() {
        var settings = PaySettings()
        settings.appliesOvertimePremium = false
        #expect(summary(week(from: monday, days: 5, hours: 10), settings: settings).hoursPay == 750)
    }

    @Test func semaineACheval() {
        // Lundi 28/09 → vendredi 02/10, 5 x 8 h : la base de 35 h est dépassée le vendredi 2.
        let days = week(from: date(2026, 9, 28), days: 5, hours: 8)
        let settings = PaySettings()
        let september = PaySummary(days: PayCalculator.payByDay(
            for: days, in: AppCalendar.monthRange(containing: date(2026, 9, 1)), settings: settings))
        let october = summary(days, month: true)

        #expect(september.totalMinutes == 24 * 60)
        #expect(september.overtimeMinutes == 0)
        #expect(october.totalMinutes == 16 * 60)
        #expect(october.overtimeMinutes == 5 * 60)
    }

    @Test func ordreDesJoursSansImportance() {
        let days = week(from: monday, days: 5, hours: 9)
        #expect(summary(days) == summary(days.reversed()))
    }

    // MARK: Paniers et zones

    @Test func paniersEtZones() {
        let days = [
            workDay(monday, meal: true, zone: 1),
            workDay(AppCalendar.adding(days: 1, to: monday), meal: true, zone: 2),
            workDay(AppCalendar.adding(days: 2, to: monday), zone: 2),
            workDay(AppCalendar.adding(days: 3, to: monday), meal: true),
        ]
        let result = summary(days)
        #expect(result.mealCount == 3)
        #expect(result.mealAmount == 34.5)
        #expect(result.zoneCounts == [1, 2, 0, 0, 0])
        #expect(result.count(for: .zone2) == 2)
        #expect(result.zoneAmount == 15)
        #expect(result.totalAmount == 529.5)
    }

    @Test func zoneInconnueIgnoree() {
        let result = summary([workDay(monday, zone: 9), workDay(AppCalendar.adding(days: 1, to: monday), zone: -1)])
        #expect(result.zoneDays == 0)
        #expect(result.zoneAmount == 0)
    }

    @Test func copieSurUnAutreJour() {
        let friday = workDay(date(2026, 10, 9), from: 7.5, to: 16.5, pause: 45, meal: true, zone: 3, notes: "Villa")
        let copy = friday.copied(to: monday)
        #expect(copy == workDay(monday, from: 7.5, to: 16.5, pause: 45, meal: true, zone: 3, notes: "Villa"))
    }
}
