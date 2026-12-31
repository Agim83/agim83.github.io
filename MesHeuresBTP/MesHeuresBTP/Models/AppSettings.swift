import Foundation
import Observation

/// Paramètres partagés par toute l'app, enregistrés sur l'iPhone à chaque modification.
@MainActor
@Observable
final class AppSettings {
    static let storageKey = "paySettings"

    var values: PaySettings {
        didSet {
            if values != oldValue { save() }
        }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.values = defaults.data(forKey: Self.storageKey)
            .flatMap { try? JSONDecoder().decode(PaySettings.self, from: $0) } ?? PaySettings()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(values) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
