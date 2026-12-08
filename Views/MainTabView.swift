import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            PhotoLogView()
                .tabItem {
                    Label("Photos", systemImage: "camera.fill")
                }

            AnalysisView()
                .tabItem {
                    Label("Analysis", systemImage: "chart.bar.fill")
                }

            DailyTrackerView()
                .tabItem {
                    Label("Tracker", systemImage: "checkmark.circle.fill")
                }

            GuidesView()
                .tabItem {
                    Label("Guides", systemImage: "book.fill")
                }
        }
        .preferredColorScheme(.dark)
    }
}
