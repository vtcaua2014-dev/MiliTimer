import ActivityKit
import Foundation

struct StopwatchActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var startDate: Date
        var elapsedWhenPaused: TimeInterval
        var isRunning: Bool
        var displayMode: String
    }
}
