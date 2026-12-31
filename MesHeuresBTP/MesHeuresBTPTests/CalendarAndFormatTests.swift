import Foundation
import Testing
@testable import MesHeuresBTP

struct CalendarAndFormatTests {
    @Test func semaineDuLundiAuDimanche() {
        let days = AppCalendar.daysOfWeek(containing: date(2026, 10, 18))
        #expect(days.first == date(2026, 10, 12))
        #expect(days.last == date(2026, 10, 18))
        #expect(days.map(Format.shortDay) == ["Lun 12", "Mar 13", "Mer 14", "Jeu 15", "Ven 16", "Sam 17", "Dim 18"])
    }

    @Test(arguments: [
        (date(2026, 10, 14), "Semaine 42 - Octobre 2026", "du 12 au 18 octobre"),
        (date(2026, 10, 1), "Semaine 40 - Octobre 2026", "du 28 septembre au 4 octobre"),
        (date(2027, 1, 2), "Semaine 53 - Décembre 2026", "du 28 décembre au 3 janvier"),
        (date(2027, 1, 4), "Semaine 1 - Janvier 2027", "du 4 au 10 janvier"),
    ])
    func titreDeSemaine(day: Date, title: String, subtitle: String) {
        #expect(Format.week(day) == title)
        #expect(Format.weekDays(day) == subtitle)
    }

    @Test func aujourdhuiSuitLeFuseauDuTelephone() {
        // 31/12/2026 à 23:30 UTC : déjà le 1er janvier à Paris, encore le 31 à New York.
        let now = date(2026, 12, 31).addingTimeInterval(23.5 * 3600)
        #expect(AppCalendar.today(now: now, deviceTimeZone: TimeZone(identifier: "Europe/Paris")!) == date(2027, 1, 1))
        #expect(AppCalendar.today(now: now, deviceTimeZone: TimeZone(identifier: "America/New_York")!) == date(2026, 12, 31))
    }

    @Test func semainesCompletesDuMois() {
        // Octobre 2026 commence un jeudi et finit un samedi.
        let range = AppCalendar.fullWeeksRange(coveringMonthOf: date(2026, 10, 15))
        #expect(range == date(2026, 9, 28)..<date(2026, 11, 2))
    }

    @Test func moisSuivantDepuisUnMoisLong() {
        #expect(AppCalendar.adding(months: 1, to: date(2026, 1, 1)) == date(2026, 2, 1))
        #expect(AppCalendar.monthRange(containing: date(2028, 2, 29)) == date(2028, 2, 1)..<date(2028, 3, 1))
    }

    @Test func durees() {
        #expect(Format.duration(minutes: 2310) == "38h30")
        #expect(Format.duration(minutes: 485) == "8h05")
        #expect(Format.duration(minutes: 0) == "0h00")
        #expect(Format.decimalHours(minutes: 2310) == "38,50")
    }

    @Test func montantsEtDates() {
        #expect(plain(Format.euros(1234.5)) == "1 234,50 €")
        #expect(plain(Format.euros(753.125)) == "753,13 €")
        #expect(Format.decimal(753.125) == "753,13")
        #expect(Format.month(date(2026, 8, 1)) == "Août 2026")
        #expect(Format.weekday(date(2026, 9, 30)) == "Mercredi 30")
        #expect(Format.longDay(date(2026, 10, 12)) == "Lundi 12 octobre")
        #expect(Format.numericDate(date(2026, 10, 2)) == "02/10/2026")
    }

    @Test(arguments: [
        ("11,50", 11.5), ("11.50", 11.5), ("12", 12), (" 1 200,5 ", 1200.5), ("0", 0), ("12,", 12),
    ] as [(String, Double)])
    func saisieDecimale(text: String, expected: Double) {
        #expect(Format.parseDecimal(text) == expected)
    }

    @Test(arguments: ["", " ", "1,2,3", "abc", "-5", "inf", "nan"])
    func saisieIllisible(text: String) {
        #expect(Format.parseDecimal(text) == nil)
    }
}
