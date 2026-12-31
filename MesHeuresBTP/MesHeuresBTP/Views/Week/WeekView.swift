import SwiftData
import SwiftUI

/// Onglet 1 : saisie rapide de la semaine.
struct WeekView: View {
    @State private var viewModel = WeekViewModel()
    @Environment(AppSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PeriodSelector(
                        title: viewModel.title,
                        subtitle: viewModel.subtitle,
                        previousLabel: "Semaine précédente",
                        nextLabel: "Semaine suivante",
                        onPrevious: viewModel.showPreviousWeek,
                        onNext: viewModel.showNextWeek
                    )
                    WeekContentView(viewModel: viewModel, range: viewModel.weekRange)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Mes heures")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Aujourd'hui", action: viewModel.showCurrentWeek)
                        .disabled(viewModel.isCurrentWeek)
                }
            }
        }
        .sheet(item: $viewModel.editedDay) { day in
            DayEditorView(
                viewModel: DayEditorViewModel(
                    date: day.date,
                    settings: settings.values,
                    store: WorkEntryStore(context: modelContext)
                )
            )
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active { viewModel.refreshToday() }
        }
    }
}

/// Résumé et liste des 7 jours. Vue séparée pour que la requête suive la semaine affichée.
private struct WeekContentView: View {
    let viewModel: WeekViewModel
    @Query private var entries: [WorkEntry]
    @Environment(AppSettings.self) private var settings

    init(viewModel: WeekViewModel, range: Range<Date>) {
        self.viewModel = viewModel
        let start = range.lowerBound
        let end = range.upperBound
        _entries = Query(filter: #Predicate<WorkEntry> { $0.date >= start && $0.date < end })
    }

    var body: some View {
        let rows = viewModel.rows(for: entries.map(\.day), settings: settings.values)

        WeekSummaryCard(
            summary: PaySummary(days: rows.compactMap(\.pay)),
            showsAmounts: settings.values.showsAmounts
        )

        VStack(spacing: 0) {
            ForEach(rows) { row in
                DayRowView(row: row) { viewModel.edit(row.date) }
                if row.id != rows.last?.id {
                    Divider().padding(.leading)
                }
            }
        }
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }
}

#if DEBUG
#Preview {
    WeekView().previewEnvironment()
}
#endif
