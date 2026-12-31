import SwiftUI

/// Champ numérique décimal acceptant la virgule comme le point.
///
/// Toucher le champ le vide : on tape directement le nouveau montant, l'ancien restant visible
/// en grisé. Sans saisie, il est conservé. La valeur est mise à jour à chaque frappe ; le texte
/// n'est remis en forme (« 11,5 » → « 11,50 ») qu'en quittant le champ.
struct DecimalField<Field: Hashable>: View {
    let title: String
    let unit: String
    @Binding var value: Double
    let field: Field
    let focus: FocusState<Field?>.Binding

    @State private var text = ""
    @State private var valueBeforeEditing = 0.0

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                TextField(Format.decimal(valueBeforeEditing), text: $text)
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
            guard focus.wrappedValue == field else { return }
            if text.isEmpty {
                value = valueBeforeEditing
            } else if let newValue = Format.parseDecimal(text) {
                value = newValue
            }
        }
        .onChange(of: focus.wrappedValue) { oldField, newField in
            if newField == field {
                valueBeforeEditing = value
                text = ""
            } else if oldField == field {
                text = Format.decimal(value)
            }
        }
    }
}
