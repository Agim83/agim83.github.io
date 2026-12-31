import Foundation

/// Zone de déplacement. La valeur brute (0 à 5) est celle enregistrée dans `WorkEntry`.
enum TravelZone: Int, CaseIterable, Identifiable, Sendable {
    case depot = 0
    case zone1, zone2, zone3, zone4, zone5

    var id: Int { rawValue }

    /// Zones donnant droit à une prime (1 à 5).
    static let paid: [TravelZone] = allCases.filter { $0 != .depot }

    /// « Aucune », « Z1 »…
    var shortName: String {
        self == .depot ? "Aucune" : "Z\(rawValue)"
    }

    /// « Aucune / Dépôt », « Zone 1 »…
    var name: String {
        self == .depot ? "Aucune / Dépôt" : "Zone \(rawValue)"
    }
}
