import Foundation
import SwiftData

/// Journée de travail enregistrée dans SwiftData. Une journée sans `WorkEntry` est un repos.
@Model
final class WorkEntry {
    @Attribute(.unique) var id: UUID
    /// Jour travaillé, normalisé à minuit. Une seule entrée par jour.
    @Attribute(.unique) var date: Date
    var startTime: Date
    var endTime: Date
    var breakDurationMinutes: Int
    /// Panier repas.
    var hasMealAllowance: Bool
    /// Zone de déplacement : 0 = aucune / dépôt, 1 à 5 = zones.
    var travelZone: Int
    /// Chantier, client ou remarque.
    var notes: String

    init(id: UUID = UUID(), day: WorkDay) {
        self.id = id
        self.date = day.date
        self.startTime = day.startTime
        self.endTime = day.endTime
        self.breakDurationMinutes = day.breakDurationMinutes
        self.hasMealAllowance = day.hasMealAllowance
        self.travelZone = day.travelZone
        self.notes = day.notes
    }

    /// Durée nette travaillée en heures décimales : (fin - début) - pause.
    var workedHours: Double {
        day.workedHours
    }

    /// Copie de l'entrée, pour l'affichage, les calculs et l'export.
    var day: WorkDay {
        WorkDay(
            date: date,
            startTime: startTime,
            endTime: endTime,
            breakDurationMinutes: breakDurationMinutes,
            hasMealAllowance: hasMealAllowance,
            travelZone: travelZone,
            notes: notes
        )
    }

    /// Reporte les valeurs saisies ; l'identifiant et la date ne changent pas.
    func update(with day: WorkDay) {
        startTime = day.startTime
        endTime = day.endTime
        breakDurationMinutes = day.breakDurationMinutes
        hasMealAllowance = day.hasMealAllowance
        travelZone = day.travelZone
        notes = day.notes
    }
}
