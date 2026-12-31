import Foundation
import Observation

/// Saisie d'une journée. Les modifications portent sur un brouillon : rien n'est enregistré
/// avant l'appel à `save()`.
@MainActor
@Observable
final class DayEditorViewModel {
    static let quickBreaks = [0, 30, 45, 60]

    var draft: WorkDay
    /// La journée existe déjà en base (elle peut donc être effacée).
    private(set) var isExisting = false
    /// Dernière journée saisie avant celle-ci, proposée à la copie.
    private(set) var previousDay: WorkDay?
    var errorMessage: String?

    private let original: WorkDay
    private let store: WorkEntryStore

    init(date: Date, settings: PaySettings, store: WorkEntryStore) {
        self.store = store
        var day = WorkDay(date: date, defaults: settings)
        var failure: String?
        do {
            if let entry = try store.entry(on: date) {
                day = entry.day
                isExisting = true
            }
            previousDay = try store.lastEntry(before: date)?.day
        } catch {
            failure = "Lecture impossible : \(error.localizedDescription)"
        }
        draft = day
        original = day
        errorMessage = failure
    }

    var title: String { Format.weekday(draft.date) }
    var subtitle: String { Format.month(draft.date) }
    var hasChanges: Bool { draft != original }

    /// « Ven 9 : 8h00, panier, Z2 »
    var previousDaySummary: String? {
        guard let previousDay else { return nil }
        var parts = [Format.duration(minutes: previousDay.workedMinutes)]
        if previousDay.hasMealAllowance { parts.append("panier") }
        if previousDay.travelZone > 0 { parts.append("Z\(previousDay.travelZone)") }
        if !previousDay.notes.isEmpty { parts.append(previousDay.notes) }
        return "\(Format.shortDay(previousDay.date)) : \(parts.joined(separator: ", "))"
    }

    func copyPreviousDay() {
        guard let previousDay else { return }
        draft = previousDay.copied(to: draft.date)
    }

    /// Retourne `true` si l'enregistrement a réussi.
    func save() -> Bool {
        draft.notes = draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return perform("Enregistrement impossible") { try store.save(draft) }
    }

    /// Retourne `true` si la journée a bien été effacée.
    func delete() -> Bool {
        perform("Suppression impossible") { try store.delete(on: draft.date) }
    }

    private func perform(_ failureTitle: String, _ action: () throws -> Void) -> Bool {
        do {
            try action()
            return true
        } catch {
            errorMessage = "\(failureTitle) : \(error.localizedDescription)"
            return false
        }
    }
}
