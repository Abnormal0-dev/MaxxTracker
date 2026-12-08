import SwiftUI
import SwiftData

@main
struct LooksmaxApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .modelContainer(for: DailyLog.self)
        }
    }
}
