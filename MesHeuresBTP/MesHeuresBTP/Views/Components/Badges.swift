import SwiftUI

/// Badge « panier repas » : coloré si le panier est actif.
struct MealBadge: View {
    let isActive: Bool

    var body: some View {
        Image(systemName: "fork.knife")
            .font(.footnote.weight(.semibold))
            .badgeStyle(isActive ? Color.accentFill : nil)
    }
}

/// Badge « zone » : « Z2 », ou un tiret sans déplacement.
struct ZoneBadge: View {
    let zone: Int

    var body: some View {
        Text(zone > 0 ? "Z\(zone)" : "–")
            .font(.footnote.weight(.bold))
            .monospacedDigit()
            .badgeStyle(zone > 0 ? Color.zoneFill : nil)
    }
}

private extension View {
    func badgeStyle(_ color: Color?) -> some View {
        foregroundStyle(color == nil ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.white))
            .frame(minWidth: 34, minHeight: 30)
            .background(
                color ?? Color(.tertiarySystemFill),
                in: RoundedRectangle(cornerRadius: 9, style: .continuous)
            )
    }
}
