import SwiftData
import SwiftUI

@main
struct MesHeuresBTPApp: App {
    @State private var settings: AppSettings
    private let container: Result<ModelContainer, Error>

    init() {
        #if DEBUG
        // Base et réglages vierges pour les tests d'interface automatisés.
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        if isUITesting {
            UserDefaults.standard.removeObject(forKey: AppSettings.storageKey)
        }
        #else
        let isUITesting = false
        #endif

        // Segments proportionnels à leur texte : « Aucune » reste entier sur un petit iPhone.
        UISegmentedControl.appearance().apportionsSegmentWidthsByContent = true

        _settings = State(initialValue: AppSettings())
        container = Result {
            // Ce dossier n'existe pas au tout premier lancement : sans lui, CoreData remplit la
            // console d'erreurs (sans conséquence) avant de le créer lui-même.
            try FileManager.default.createDirectory(
                at: .applicationSupportDirectory, withIntermediateDirectories: true)
            return try ModelContainer(
                for: WorkEntry.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: isUITesting)
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            content
                .environment(settings)
                .environment(\.locale, AppCalendar.locale)
                .environment(\.calendar, AppCalendar.calendar)
                .environment(\.timeZone, AppCalendar.timeZone)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch container {
        case .success(let container):
            RootTabView().modelContainer(container)
        case .failure(let error):
            ContentUnavailableView(
                "Données inaccessibles",
                systemImage: "externaldrive.badge.exclamationmark",
                description: Text("Redémarrez l'iPhone puis relancez l'app.\n\(error.localizedDescription)")
            )
        }
    }
}
