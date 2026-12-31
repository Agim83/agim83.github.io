import Foundation
import Testing
@testable import MesHeuresBTP

struct MonthReportTests {
    private let workDays = [
        workDay(date(2026, 9, 30)),
        workDay(date(2026, 10, 1), meal: true, zone: 2, notes: "École; bât. \"B\""),
        workDay(date(2026, 10, 2), from: 7.5, to: 16.5, pause: 0, zone: 1),
    ]

    private func report(showsAmounts: Bool = true) -> MonthReport {
        var settings = PaySettings()
        settings.showsAmounts = showsAmounts
        return MonthReport(month: date(2026, 10, 1), workDays: workDays, settings: settings)
    }

    @Test func texteAvecMontants() {
        #expect(plain(report().text) == """
            Relevé d'heures - Octobre 2026

            Jours travaillés : 2
            Heures normales : 17h00
            Heures sup. : 0h00
            Total heures : 17h00
            Paniers repas : 1 (11,50 €)
            Déplacements : 2 (9,00 €)
            - Zone 1 : 1 (3,00 €)
            - Zone 2 : 1 (6,00 €)
            Estimation totale : 275,50 €

            DÉTAIL
            Jeu 1 : 8h00 | 08:00-17:00 | pause 1h00 | panier | Z2 | École; bât. "B"
            Ven 2 : 9h00 | 07:30-16:30 | Z1
            """)
    }

    @Test func texteSansMontants() {
        #expect(!report(showsAmounts: false).text.contains("€"))
        #expect(!report(showsAmounts: false).csv.contains("€"))
    }

    @Test func csv() {
        let lines = report().csv.components(separatedBy: "\r\n")
        #expect(lines.count == 5)
        #expect(lines[1] == #"01/10/2026;Jeu 1;08:00;17:00;60;8,00;8,00;0,00;1;2;"École; bât. ""B""";120,00;11,50;6,00;137,50"#)
        #expect(lines[2] == "02/10/2026;Ven 2;07:30;16:30;0;9,00;9,00;0,00;0;1;;135,00;0,00;3,00;138,00")
        #expect(lines[3] == "TOTAL;;;;;17,00;17,00;0,00;1;;;255,00;11,50;9,00;275,50")
        #expect(lines[4].isEmpty)
        #expect(report().csvFileName == "MesHeures_2026-10.csv")
    }

    @Test func moisVide() {
        let empty = MonthReport(month: date(2026, 11, 1), workDays: workDays, settings: PaySettings())
        #expect(empty.isEmpty)
        #expect(empty.summary == PaySummary())
    }
}
