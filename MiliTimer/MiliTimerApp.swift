import SwiftUI

@main
struct MiliTimerApp: App {
    @StateObject private var stopwatch = StopwatchEngine()
    var body: some Scene {
        WindowGroup {
            StopwatchView()
                .environmentObject(stopwatch)
                .preferredColorScheme(.dark)
        }
    }
}
