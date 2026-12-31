import SwiftUI

/// Onglet 3 : paramètres et tarifs.
struct SettingsView: View {
    private enum Field: Hashable {
        case hourlyRate, meal, zone(Int)
    }

    private enum WeeklyBase: Hashable {
        case legal35, legal39, custom
    }

    @Environment(AppSettings.self) private var settings
    @State private var usesCustomBase = false
    @FocusState private var focusedField: Field?

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                weeklyBaseSection($settings.values.weeklyTargetHours)
                defaultDaySection($settings.values)
                mealSection($settings.values.mealAllowanceRate)
                zonesSection($settings.values.zoneRates)
                payRateSection($settings.values)
            }
            .navigationTitle("Paramètres")
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("OK") { focusedField = nil }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: Sections

    private func weeklyBaseSection(_ hours: Binding<Double>) -> some View {
        Section {
            Picker("Base hebdomadaire", selection: weeklyBase(hours)) {
                Text("35 h").tag(WeeklyBase.legal35)
                Text("39 h").tag(WeeklyBase.legal39)
                Text("Personnalisé").tag(WeeklyBase.custom)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if weeklyBase(hours).wrappedValue == .custom {
                Stepper(value: hours, in: 1...60, step: 0.5) {
                    LabeledContent("Heures par semaine") {
                        Text(Format.duration(minutes: Int(hours.wrappedValue * 60)))
                            .monospacedDigit()
                    }
                }
                // Reste sur « Personnalisé » même si l'on passe par 35 ou 39 h en ajustant.
                .onAppear { usesCustomBase = true }
            }
        } header: {
            Text("Base hebdomadaire")
        } footer: {
            Text("Au-delà de cette base, les heures de la semaine sont supplémentaires.")
        }
    }

    private func defaultDaySection(_ values: Binding<PaySettings>) -> some View {
        Section {
            DatePicker(
                "Début", selection: time(values.defaultStartMinutes), displayedComponents: .hourAndMinute)
            DatePicker(
                "Fin", selection: time(values.defaultEndMinutes), displayedComponents: .hourAndMinute)
            Stepper(value: values.defaultBreakMinutes, in: 0...240, step: 5) {
                LabeledContent("Pause") {
                    Text(Format.duration(minutes: values.wrappedValue.defaultBreakMinutes))
                        .monospacedDigit()
                }
            }
        } header: {
            Text("Horaires par défaut")
        } footer: {
            Text("Proposés à la création d'une nouvelle journée.")
        }
    }

    private func mealSection(_ rate: Binding<Double>) -> some View {
        Section("Panier repas") {
            DecimalField(title: "Montant du panier", unit: "€", value: rate, field: Field.meal, focus: $focusedField)
        }
    }

    private func zonesSection(_ rates: Binding<[Double]>) -> some View {
        Section("Zones de déplacement") {
            ForEach(TravelZone.paid) { zone in
                DecimalField(
                    title: zone.name,
                    unit: "€",
                    value: rates[zone.rawValue - 1],
                    field: Field.zone(zone.rawValue),
                    focus: $focusedField
                )
            }
        }
    }

    private func payRateSection(_ values: Binding<PaySettings>) -> some View {
        Section {
            Toggle("Afficher les montants en euros", isOn: values.showsAmounts)
            if values.wrappedValue.showsAmounts {
                DecimalField(
                    title: "Taux horaire", unit: "€/h", value: values.hourlyRate,
                    field: Field.hourlyRate, focus: $focusedField)
                Toggle("Majorer les heures sup.", isOn: values.appliesOvertimePremium)
            }
        } header: {
            Text("Rémunération")
        } footer: {
            if values.wrappedValue.showsAmounts {
                Text("""
                    Taux net ou brut, au choix (0 pour ne pas valoriser les heures). Majoration légale : \
                    +25 % jusqu'à 43 h par semaine, +50 % ensuite. L'estimation est indicative.
                    """)
            } else {
                Text("Seuls les heures, les paniers et les zones sont affichés, y compris dans l'export.")
            }
        }
    }

    // MARK: Conversions

    private func weeklyBase(_ hours: Binding<Double>) -> Binding<WeeklyBase> {
        Binding {
            if usesCustomBase { return .custom }
            switch hours.wrappedValue {
            case 35: return .legal35
            case 39: return .legal39
            default: return .custom
            }
        } set: { base in
            usesCustomBase = base == .custom
            switch base {
            case .legal35: hours.wrappedValue = 35
            case .legal39: hours.wrappedValue = 39
            case .custom: break
            }
        }
    }

    /// Présente des minutes depuis minuit sous la forme attendue par `DatePicker`.
    private func time(_ minutes: Binding<Int>) -> Binding<Date> {
        let referenceDay = AppCalendar.startOfDay(.now)
        return Binding {
            AppCalendar.time(minutesFromMidnight: minutes.wrappedValue, on: referenceDay)
        } set: {
            minutes.wrappedValue = AppCalendar.minutesFromMidnight($0)
        }
    }
}

#if DEBUG
#Preview {
    SettingsView().previewEnvironment()
}
#endif
