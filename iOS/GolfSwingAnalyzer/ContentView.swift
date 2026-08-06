import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            AnalyzeView()
                .tabItem { Label("Analyze", systemImage: "camera.aperture") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .tint(.green)
    }
}

#Preview {
    ContentView()
}
