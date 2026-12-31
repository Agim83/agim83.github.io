import Foundation
import Testing
@testable import MesHeuresBTP

@MainActor
struct AppSettingsTests {
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "tests-\(UUID().uuidString)")!
    }

    @Test func valeursParDefaut() {
        let settings = AppSettings(defaults: makeDefaults()).values
        #expect(settings == PaySettings())
        #expect(settings.rate(forZone: 0) == 0)
        #expect(settings.rate(forZone: 1) == 3)
        #expect(settings.rate(forZone: 5) == 15)
        #expect(settings.rate(forZone: 6) == 0)
    }

    @Test func modificationsEnregistrees() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults)
        settings.values.hourlyRate = 17.25
        settings.values.zoneRates[1] = 7
        settings.values.weeklyTargetHours = 39

        let reloaded = AppSettings(defaults: defaults).values
        #expect(reloaded.hourlyRate == 17.25)
        #expect(reloaded.zoneRates == [3, 7, 9, 12, 15])
        #expect(reloaded.weeklyTargetHours == 39)
    }

    @Test func reglageAbsentPrendSaValeurParDefaut() throws {
        let json = Data(#"{"hourlyRate": 20, "zoneRates": [1, 2]}"#.utf8)
        let settings = try JSONDecoder().decode(PaySettings.self, from: json)
        #expect(settings.hourlyRate == 20)
        #expect(settings.zoneRates == [3, 6, 9, 12, 15])
        #expect(settings.showsAmounts)
    }
}
