import SwiftData
import SwiftUI

/// Onglet 2 : récapitulatif du mois et export.
struct MonthView: View {
    @State private var viewModel = MonthViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PeriodSelector(
                        title: viewModel.title,
                        previousLabel: "Mois précédent",
                        nextLabel: "Mois suivant",
                        onPrevious: viewModel.showPreviousMonth,
                        onNext: viewModel.showNextMonth
                    )
                    MonthContentView(viewModel: viewModel, range: viewModel.loadedRange)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Récapitulatif")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Ce mois-ci", action: viewModel.showCurrentMonth)
                        .disabled(viewModel.isCurrentMonth)
                }
            }
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active { viewModel.refreshToday() }
        }
    }
}

/// Tableau de bord. Vue séparée pour que la requête suive le mois affiché.
private struct MonthContentView: View {
    let viewModel: MonthViewModel
    @Query private var entries: [WorkEntry]
    @Environment(AppSettings.self) private var settings

    init(viewModel: MonthViewModel, range: Range<Date>) {
        self.viewModel = viewModel
        let start = range.lowerBound
        let end = range.upperBound
        _entries = Query(filter: #Predicate<WorkEntry> { $0.date >= start && $0.date < end })
    }

    var body: some View {
        let report = viewModel.report(for: entries.map(\.day), settings: settings.values)

        if report.isEmpty {
            ContentUnavailableView(
                "Aucune journée ce mois-ci",
                systemImage: "calendar.badge.plus",
                description: Text("Saisissez vos heures dans l'onglet Semaine.")
            )
            .padding(.top, 60)
        } else {
            MonthHoursCard(summary: report.summary)
            MonthAllowancesCard(summary: report.summary, settings: report.settings)
            if report.settings.showsAmounts {
                MonthEstimateCard(summary: report.summary, settings: report.settings)
            }
            MonthExportCard(report: report)
        }
    }
}

#if DEBUG
#Preview {
    MonthView().previewEnvironment()
}
#endif
