import Foundation
import SwiftData
import Testing
@testable import MesHeuresBTP

@MainActor
struct WorkEntryStoreTests {
    private let monday = date(2026, 10, 12)
    private let friday = date(2026, 10, 9)
    private let container: ModelContainer
    private let store: WorkEntryStore

    init() throws {
        container = try ModelContainer(
            for: WorkEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        store = WorkEntryStore(context: container.mainContext)
    }

    private func count() throws -> Int {
        try container.mainContext.fetchCount(FetchDescriptor<WorkEntry>())
    }

    private func editor(_ day: Date, settings: PaySettings = PaySettings()) -> DayEditorViewModel {
        DayEditorViewModel(date: day, settings: settings, store: store)
    }

    @Test func uneSeuleEntreeParJour() throws {
        try store.save(workDay(monday))
        try store.save(workDay(monday.addingTimeInterval(9 * 3600), zone: 2, notes: "Villa"))

        #expect(try count() == 1)
        let entry = try #require(try store.entry(on: monday))
        #expect(entry.date == monday)
        #expect(entry.travelZone == 2)
        #expect(entry.notes == "Villa")
        #expect(entry.workedHours == 8)
    }

    @Test func suppression() throws {
        try store.save(workDay(monday))
        try store.delete(on: monday)
        try store.delete(on: friday)
        #expect(try count() == 0)
    }

    @Test func nouvelleJourneePreremplie() {
        var settings = PaySettings()
        settings.defaultStartMinutes = 7 * 60 + 30
        settings.defaultBreakMinutes = 45
        let editor = editor(monday, settings: settings)

        #expect(editor.draft == workDay(monday, from: 7.5, to: 17, pause: 45))
        #expect(!editor.isExisting)
        #expect(!editor.hasChanges)
        #expect(editor.previousDay == nil)
        #expect(editor.previousDaySummary == nil)
    }

    @Test func copieDuVendrediAuLundi() throws {
        try store.save(workDay(friday, from: 7, to: 16, meal: true, zone: 3, notes: "École"))
        try store.save(workDay(date(2026, 10, 13)))

        let editor = editor(monday)
        #expect(editor.previousDaySummary == "Ven 9 : 8h00, panier, Z3, École")
        editor.copyPreviousDay()
        #expect(editor.hasChanges)
        #expect(try count() == 2, "Rien n'est enregistré avant la validation")

        #expect(editor.save())
        #expect(try store.entry(on: monday)?.day == workDay(monday, from: 7, to: 16, meal: true, zone: 3, notes: "École"))
    }

    @Test func effacerDepuisLaSaisie() throws {
        try store.save(workDay(monday))
        let editor = editor(monday)
        #expect(editor.isExisting)
        #expect(editor.delete())
        #expect(try count() == 0)
    }

    @Test func fichierCSVLisibleParExcel() throws {
        let report = MonthReport(month: monday, workDays: [workDay(monday, notes: "Été")], settings: PaySettings())
        let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let url = try MonthCSVFile(report: report).write(to: directory)
        #expect(url.lastPathComponent == "MesHeures_2026-10.csv")
        let data = try Data(contentsOf: url)
        #expect(Array(data.prefix(3)) == [0xEF, 0xBB, 0xBF])
        #expect(String(decoding: data, as: UTF8.self).contains("Été"))
    }
}
