import SwiftUI

/// Ligne d'un jour : date, heures (ou « Repos »), badges panier et zone.
struct DayRowView: View {
    let row: WeekViewModel.DayRow
    let action: () -> Void

    private var day: WorkDay? { row.pay?.day }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(Format.shortDay(row.date))
                    .font(.body.weight(row.isToday ? .bold : .medium))
                    .monospacedDigit()
                    .foregroundStyle(row.isToday ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                    .frame(minWidth: 62, alignment: .leading)

                VStack(alignment: .leading, spacing: 1) {
                    if let day {
                        Text(Format.duration(minutes: day.workedMinutes))
                            .font(.body.weight(.semibold))
                            .monospacedDigit()
                        Text(detail(for: day))
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } else {
                        Text("Repos")
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                MealBadge(isActive: day?.hasMealAllowance ?? false)
                ZoneBadge(zone: day?.travelZone ?? 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(accessibilityText)
        .accessibilityHint("Modifier la journée")
        .accessibilityIdentifier("jour-\(Format.numericDate(row.date))")
    }

    private func detail(for day: WorkDay) -> String {
        let hours = "\(Format.time(day.startTime)) - \(Format.time(day.endTime))"
        return day.notes.isEmpty ? hours : "\(hours) · \(day.notes)"
    }

    private var accessibilityText: String {
        guard let day else { return "\(Format.longDay(row.date)), repos" }
        var parts = [Format.longDay(row.date), Format.duration(minutes: day.workedMinutes)]
        if day.hasMealAllowance { parts.append("panier repas") }
        if day.travelZone > 0 { parts.append("zone \(day.travelZone)") }
        if !day.notes.isEmpty { parts.append(day.notes) }
        return parts.joined(separator: ", ")
    }
}
