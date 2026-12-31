import Foundation

/// Paramètres et tarifs de l'utilisateur.
struct PaySettings: Codable, Equatable, Sendable {
    /// Taux horaire (€). 0 = non renseigné.
    var hourlyRate: Double = 15
    /// Montant d'un panier repas (€).
    var mealAllowanceRate: Double = 11.5
    /// Montants des zones 1 à 5 (€), dans l'ordre.
    var zoneRates: [Double] = [3, 6, 9, 12, 15]
    /// Base hebdomadaire au-delà de laquelle les heures sont supplémentaires.
    var weeklyTargetHours: Double = 35
    /// Majorer les heures supplémentaires (+25 % puis +50 %) dans l'estimation.
    var appliesOvertimePremium: Bool = true
    /// Afficher les montants en euros.
    var showsAmounts: Bool = true

    /// Horaires par défaut d'une nouvelle journée, en minutes depuis minuit.
    var defaultStartMinutes: Int = 8 * 60
    var defaultEndMinutes: Int = 17 * 60
    var defaultBreakMinutes: Int = 60

    var weeklyTargetMinutes: Int {
        Int((weeklyTargetHours * 60).rounded())
    }

    /// Prime correspondant à une zone (0 pour « Aucune / Dépôt »).
    func rate(forZone zone: Int) -> Double {
        zoneRates.indices.contains(zone - 1) ? zoneRates[zone - 1] : 0
    }
}

extension PaySettings {
    /// Lecture tolérante : un réglage absent (ajouté par une version plus récente de l'app)
    /// prend sa valeur par défaut au lieu de faire perdre tous les autres.
    init(from decoder: Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func read<Value: Decodable>(_ key: CodingKeys, into value: inout Value) throws {
            value = try container.decodeIfPresent(Value.self, forKey: key) ?? value
        }
        try read(.hourlyRate, into: &hourlyRate)
        try read(.mealAllowanceRate, into: &mealAllowanceRate)
        try read(.weeklyTargetHours, into: &weeklyTargetHours)
        try read(.appliesOvertimePremium, into: &appliesOvertimePremium)
        try read(.showsAmounts, into: &showsAmounts)
        try read(.defaultStartMinutes, into: &defaultStartMinutes)
        try read(.defaultEndMinutes, into: &defaultEndMinutes)
        try read(.defaultBreakMinutes, into: &defaultBreakMinutes)

        var savedRates: [Double] = []
        try read(.zoneRates, into: &savedRates)
        if savedRates.count == zoneRates.count {
            zoneRates = savedRates
        }
    }
}
