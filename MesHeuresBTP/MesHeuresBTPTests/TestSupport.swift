import Foundation
@testable import MesHeuresBTP

func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
    AppCalendar.calendar.date(from: DateComponents(year: year, month: month, day: day))!
}

/// Journée de `start` à `end`, en heures décimales (8.5 = 08:30).
func workDay(
    _ day: Date, from start: Double = 8, to end: Double = 17, pause: Int = 60,
    meal: Bool = false, zone: Int = 0, notes: String = ""
) -> WorkDay {
    WorkDay(
        date: day,
        startTime: AppCalendar.time(minutesFromMidnight: Int(start * 60), on: day),
        endTime: AppCalendar.time(minutesFromMidnight: Int(end * 60), on: day),
        breakDurationMinutes: pause,
        hasMealAllowance: meal,
        travelZone: zone,
        notes: notes
    )
}

/// Remplace les espaces insécables des montants français par des espaces simples.
func plain(_ text: String) -> String {
    text.replacingOccurrences(of: "\u{00A0}", with: " ").replacingOccurrences(of: "\u{202F}", with: " ")
}
