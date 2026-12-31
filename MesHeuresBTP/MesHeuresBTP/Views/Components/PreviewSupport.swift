#if DEBUG
import SwiftData
import SwiftUI

extension View {
    /// Données d'exemple pour les aperçus Xcode (jamais écrites sur l'appareil).
    @MainActor
    func previewEnvironment() -> some View {
        environment(AppSettings(defaults: UserDefaults(suiteName: "preview") ?? .standard))
            .environment(\.locale, AppCalendar.locale)
            .environment(\.calendar, AppCalendar.calendar)
            .environment(\.timeZone, AppCalendar.timeZone)
            .modelContainer(PreviewData.container)
    }
}

@MainActor
private enum PreviewData {
    static let container: ModelContainer = {
        do {
            let container = try ModelContainer(
                for: WorkEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
            let monday = AppCalendar.startOfWeek(AppCalendar.today())
            for index in 0..<4 {
                var day = WorkDay(date: AppCalendar.adding(days: index, to: monday), defaults: PaySettings())
                day.breakDurationMinutes = 30
                day.hasMealAllowance = index != 2
                day.travelZone = index
                day.notes = "Résidence Les Pins"
                container.mainContext.insert(WorkEntry(day: day))
            }
            return container
        } catch {
            fatalError("Aperçu indisponible : \(error)")
        }
    }()
}
#endif
