import SwiftUI

/// Feuille de saisie d'une journée.
struct DayEditorView: View {
    @State private var viewModel: DayEditorViewModel
    @State private var isConfirmingDeletion = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: DayEditorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                copySection
                hoursSection
                mealSection
                zoneSection
                notesSection
                if viewModel.isExisting { deletionSection }
            }
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text(viewModel.title)
                            .font(.headline)
                        Text(viewModel.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        if viewModel.save() { dismiss() }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .interactiveDismissDisabled(viewModel.hasChanges)
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.draft.hasMealAllowance)
        .sensoryFeedback(.selection, trigger: viewModel.draft.travelZone)
        .alert(
            "Une erreur est survenue",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: Sections

    private var copySection: some View {
        Section {
            Button(action: viewModel.copyPreviousDay) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Copier la journée précédente")
                        Text(viewModel.previousDaySummary ?? "Aucune journée saisie avant celle-ci")
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                } icon: {
                    Image(systemName: "doc.on.doc")
                }
            }
            .disabled(viewModel.previousDay == nil)
            .accessibilityIdentifier("copier")
        }
    }

    private var hoursSection: some View {
        Section {
            DatePicker("Début", selection: $viewModel.draft.startTime, displayedComponents: .hourAndMinute)
            DatePicker("Fin", selection: $viewModel.draft.endTime, displayedComponents: .hourAndMinute)

            VStack(alignment: .leading, spacing: 10) {
                Stepper(value: $viewModel.draft.breakDurationMinutes, in: 0...240, step: 5) {
                    LabeledContent("Pause") {
                        Text(Format.duration(minutes: viewModel.draft.breakDurationMinutes))
                            .monospacedDigit()
                    }
                }
                HStack {
                    ForEach(DayEditorViewModel.quickBreaks, id: \.self) { minutes in
                        breakButton(minutes)
                    }
                }
            }
            .padding(.vertical, 4)

            LabeledContent("Durée nette") {
                Text(Format.duration(minutes: viewModel.draft.workedMinutes))
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.tint)
                    .accessibilityIdentifier("duree-nette")
            }
        } header: {
            Text("Horaires")
        } footer: {
            if viewModel.draft.breakExceedsPresence {
                Text("La pause est aussi longue que le temps de présence : vérifiez les horaires.")
                    .foregroundStyle(.red)
            } else if viewModel.draft.endsNextDay {
                Text("Poste de nuit : la fin est comptée le lendemain.")
            }
        }
    }

    private func breakButton(_ minutes: Int) -> some View {
        let isSelected = viewModel.draft.breakDurationMinutes == minutes
        return Button {
            viewModel.draft.breakDurationMinutes = minutes
        } label: {
            Text(minutes == 60 ? "1h" : "\(minutes)m")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .frame(maxWidth: .infinity, minHeight: 36)
                .foregroundStyle(isSelected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                .background(
                    isSelected ? Color.accentFill : Color(.tertiarySystemFill),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
        }
        // Sans ce style, un appui n'importe où sur la ligne du formulaire activerait un bouton.
        .buttonStyle(.borderless)
        .accessibilityLabel("Pause de \(minutes) minutes")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var mealSection: some View {
        Section {
            Toggle(isOn: $viewModel.draft.hasMealAllowance) {
                HStack(spacing: 14) {
                    Image(systemName: "fork.knife")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(viewModel.draft.hasMealAllowance ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                        .frame(width: 44, height: 44)
                        .background(
                            viewModel.draft.hasMealAllowance ? Color.accentFill : Color(.tertiarySystemFill),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                    Text("Panier repas")
                        .font(.title3.weight(.semibold))
                }
                .padding(.vertical, 4)
            }
            .tint(.accentFill)
            .accessibilityIdentifier("panier")
        }
    }

    private var zoneSection: some View {
        Section("Zone de déplacement") {
            Picker("Zone de déplacement", selection: $viewModel.draft.travelZone) {
                ForEach(TravelZone.allCases) { zone in
                    Text(zone.shortName).tag(zone.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }

    private var notesSection: some View {
        Section("Chantier") {
            TextField("Nom du chantier, client ou remarque", text: $viewModel.draft.notes)
                .submitLabel(.done)
                .accessibilityIdentifier("chantier")
        }
    }

    private var deletionSection: some View {
        Section {
            Button("Effacer la journée", role: .destructive) {
                isConfirmingDeletion = true
            }
            .frame(maxWidth: .infinity)
            .confirmationDialog(
                "Effacer cette journée ?", isPresented: $isConfirmingDeletion, titleVisibility: .visible
            ) {
                Button("Effacer", role: .destructive) {
                    if viewModel.delete() { dismiss() }
                }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Elle redeviendra un jour de repos.")
            }
        }
    }
}
