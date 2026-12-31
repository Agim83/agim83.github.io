import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            WeekView()
                .tabItem { Label("Semaine", systemImage: "calendar") }
            MonthView()
                .tabItem { Label("Mois", systemImage: "chart.bar.doc.horizontal") }
            SettingsView()
                .tabItem { Label("Paramètres", systemImage: "gearshape") }
        }
    }
}

#if DEBUG
#Preview {
    RootTabView().previewEnvironment()
}
#endif
