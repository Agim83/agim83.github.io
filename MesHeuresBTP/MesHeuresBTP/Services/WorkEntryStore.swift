import Foundation
import SwiftData

/// Lecture et écriture des journées dans SwiftData.
@MainActor
struct WorkEntryStore {
    let context: ModelContext

    func entry(on date: Date) throws -> WorkEntry? {
        let day = AppCalendar.startOfDay(date)
        var descriptor = FetchDescriptor<WorkEntry>(predicate: #Predicate { $0.date == day })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// Dernière journée saisie avant `date` (le vendredi, si l'on saisit le lundi).
    func lastEntry(before date: Date) throws -> WorkEntry? {
        let day = AppCalendar.startOfDay(date)
        var descriptor = FetchDescriptor<WorkEntry>(
            predicate: #Predicate { $0.date < day },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// Crée la journée ou met à jour celle qui existe déjà à cette date.
    func save(_ day: WorkDay) throws {
        if let existing = try entry(on: day.date) {
            existing.update(with: day)
        } else {
            context.insert(WorkEntry(day: day))
        }
        try commit()
    }

    func delete(on date: Date) throws {
        guard let existing = try entry(on: date) else { return }
        context.delete(existing)
        try commit()
    }

    private func commit() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
