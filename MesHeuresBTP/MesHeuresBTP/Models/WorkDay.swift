import Foundation

/// Copie « valeur » d'une journée, indépendante de la base de données.
///
/// Elle sert de brouillon dans l'écran de saisie et de donnée d'entrée pour les calculs et
/// l'export : ces parties restent ainsi testables sans SwiftData.
struct WorkDay: Equatable, Identifiable, Sendable {
    let date: Date
    var startTime: Date
    var endTime: Date
    var breakDurationMinutes: Int
    var hasMealAllowance: Bool
    var travelZone: Int
    var notes: String

    var id: Date { date }

    init(
        date: Date,
        startTime: Date,
        endTime: Date,
        breakDurationMinutes: Int,
        hasMealAllowance: Bool = false,
        travelZone: Int = 0,
        notes: String = ""
    ) {
        self.date = AppCalendar.startOfDay(date)
        self.startTime = startTime
        self.endTime = endTime
        self.breakDurationMinutes = breakDurationMinutes
        self.hasMealAllowance = hasMealAllowance
        self.travelZone = travelZone
        self.notes = notes
    }

    /// Nouvelle journée préremplie avec les horaires par défaut des paramètres.
    init(date: Date, defaults settings: PaySettings) {
        self.init(
            date: date,
            startTime: AppCalendar.time(minutesFromMidnight: settings.defaultStartMinutes, on: date),
            endTime: AppCalendar.time(minutesFromMidnight: settings.defaultEndMinutes, on: date),
            breakDurationMinutes: settings.defaultBreakMinutes
        )
    }

    /// Même journée de travail (horaires, pause, panier, zone, chantier) posée sur une autre date.
    func copied(to newDate: Date) -> WorkDay {
        WorkDay(
            date: newDate,
            startTime: AppCalendar.time(
                minutesFromMidnight: AppCalendar.minutesFromMidnight(startTime), on: newDate),
            endTime: AppCalendar.time(
                minutesFromMidnight: AppCalendar.minutesFromMidnight(endTime), on: newDate),
            breakDurationMinutes: breakDurationMinutes,
            hasMealAllowance: hasMealAllowance,
            travelZone: travelZone,
            notes: notes
        )
    }

    // MARK: Durées

    /// Durée nette, en minutes.
    var workedMinutes: Int {
        max(0, Self.presenceMinutes(from: startTime, to: endTime) - breakDurationMinutes)
    }

    /// Durée nette, en heures décimales (8h30 → 8,5).
    var workedHours: Double {
        Double(workedMinutes) / 60
    }

    /// Poste de nuit : l'heure de fin tombe le lendemain.
    var endsNextDay: Bool {
        AppCalendar.minutesFromMidnight(endTime) < AppCalendar.minutesFromMidnight(startTime)
    }

    /// La pause est au moins aussi longue que le temps de présence.
    var breakExceedsPresence: Bool {
        breakDurationMinutes > 0
            && breakDurationMinutes >= Self.presenceMinutes(from: startTime, to: endTime)
    }

    /// Temps de présence, pause comprise. Une fin antérieure au début (22:00 → 06:00) est
    /// comprise comme une fin le lendemain.
    private static func presenceMinutes(from start: Date, to end: Date) -> Int {
        let difference = AppCalendar.minutesFromMidnight(end) - AppCalendar.minutesFromMidnight(start)
        return difference < 0 ? difference + 24 * 60 : difference
    }
}
