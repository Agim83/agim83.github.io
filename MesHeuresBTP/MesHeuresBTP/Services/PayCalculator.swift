import Foundation

/// Détail d'une journée : répartition des heures et montants estimés.
struct DayPay: Equatable, Identifiable, Sendable {
    let day: WorkDay
    /// Heures comprises dans la base hebdomadaire.
    let regularMinutes: Int
    /// Heures supplémentaires jusqu'à la 43e heure de la semaine (+25 %).
    let firstOvertimeMinutes: Int
    /// Heures supplémentaires au-delà de la 43e heure (+50 %).
    let secondOvertimeMinutes: Int

    let regularPay: Double
    let overtimePay: Double
    let mealAmount: Double
    let zoneAmount: Double

    var id: Date { day.date }
    var overtimeMinutes: Int { firstOvertimeMinutes + secondOvertimeMinutes }
    var hoursPay: Double { regularPay + overtimePay }
    var total: Double { hoursPay + mealAmount + zoneAmount }
}

/// Totaux d'une période (semaine ou mois).
struct PaySummary: Equatable, Sendable {
    var workedDays = 0
    var regularMinutes = 0
    var firstOvertimeMinutes = 0
    var secondOvertimeMinutes = 0
    var mealCount = 0
    /// Nombre de jours par zone ; l'indice 0 correspond à la zone 1.
    var zoneCounts = [Int](repeating: 0, count: TravelZone.paid.count)

    var hoursPay = 0.0
    var mealAmount = 0.0
    var zoneAmount = 0.0

    var overtimeMinutes: Int { firstOvertimeMinutes + secondOvertimeMinutes }
    var totalMinutes: Int { regularMinutes + overtimeMinutes }
    var zoneDays: Int { zoneCounts.reduce(0, +) }
    var totalAmount: Double { hoursPay + mealAmount + zoneAmount }

    init(days: [DayPay] = []) {
        for pay in days {
            workedDays += pay.day.workedMinutes > 0 ? 1 : 0
            regularMinutes += pay.regularMinutes
            firstOvertimeMinutes += pay.firstOvertimeMinutes
            secondOvertimeMinutes += pay.secondOvertimeMinutes
            mealCount += pay.day.hasMealAllowance ? 1 : 0
            if zoneCounts.indices.contains(pay.day.travelZone - 1) {
                zoneCounts[pay.day.travelZone - 1] += 1
            }
            hoursPay += pay.hoursPay
            mealAmount += pay.mealAmount
            zoneAmount += pay.zoneAmount
        }
    }

    func count(for zone: TravelZone) -> Int {
        zoneCounts.indices.contains(zone.rawValue - 1) ? zoneCounts[zone.rawValue - 1] : 0
    }
}

/// Calcul des heures supplémentaires et de l'estimation financière.
///
/// Les heures supplémentaires se comptent par semaine civile (lundi → dimanche). Dans chaque
/// semaine, les heures sont cumulées dans l'ordre des jours : une heure devient supplémentaire
/// le jour où la base est dépassée. Une semaine à cheval sur deux mois est donc répartie
/// sans oubli ni double compte.
enum PayCalculator {
    /// Au-delà de 43 h par semaine, la majoration légale passe de 25 % à 50 %.
    static let secondTierStartMinutes = 43 * 60
    static let firstTierPremium = 0.25
    static let secondTierPremium = 0.50

    /// - Parameters:
    ///   - days: les journées saisies ; elles doivent couvrir les semaines entières de `range`.
    ///   - range: la période à retourner (semaine ou mois).
    static func payByDay(
        for days: [WorkDay], in range: Range<Date>, settings: PaySettings
    ) -> [DayPay] {
        let weeks = Dictionary(grouping: days) { AppCalendar.startOfWeek($0.date) }
        return weeks.values
            .flatMap { payForWeek($0, settings: settings) }
            .filter { range.contains($0.day.date) }
            .sorted { $0.day.date < $1.day.date }
    }

    private static func payForWeek(_ days: [WorkDay], settings: PaySettings) -> [DayPay] {
        let base = settings.weeklyTargetMinutes
        let secondTier = max(base, secondTierStartMinutes)
        var cumulated = 0

        return days.sorted { $0.date < $1.date }.map { day in
            let start = cumulated
            let end = cumulated + day.workedMinutes
            cumulated = end

            // Part de la journée [start, end] située dans chaque tranche de la semaine.
            let regular = max(0, min(end, base) - start)
            let first = max(0, min(end, secondTier) - max(start, base))
            let second = max(0, end - max(start, secondTier))

            let premium = settings.appliesOvertimePremium
            let overtimeHours =
                Double(first) / 60 * (1 + (premium ? firstTierPremium : 0))
                + Double(second) / 60 * (1 + (premium ? secondTierPremium : 0))

            return DayPay(
                day: day,
                regularMinutes: regular,
                firstOvertimeMinutes: first,
                secondOvertimeMinutes: second,
                regularPay: Double(regular) / 60 * settings.hourlyRate,
                overtimePay: overtimeHours * settings.hourlyRate,
                mealAmount: day.hasMealAllowance ? settings.mealAllowanceRate : 0,
                zoneAmount: settings.rate(forZone: day.travelZone)
            )
        }
    }
}
