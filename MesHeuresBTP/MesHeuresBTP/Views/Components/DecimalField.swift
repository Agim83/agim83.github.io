import SwiftUI

/// Champ numérique décimal acceptant la virgule comme le point.
///
/// La valeur est mise à jour à chaque frappe ; le texte n'est remis en forme (« 11,5 » →
/// « 11,50 ») qu'en quittant le champ.
struct DecimalField<Field: Hashable>: View {
    let title: String
    let unit: String
    @Binding var value: Double
    let field: Field
    let focus: FocusState<Field?>.Binding

    @State private var text = ""

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                TextField("0,00", text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .focused(focus, equals: field)
                Text(unit)
                    .accessibilityHidden(true)
            }
        }
        .onAppear { text = Format.decimal(value) }
        .onChange(of: text) {
            if focus.wrappedValue == field, let newValue = Format.parseDecimal(text) {
                value = newValue
            }
        }
        .onChange(of: focus.wrappedValue) { oldField, newField in
            if oldField == field, newField != field {
                text = Format.decimal(value)
            }
        }
    }
}
