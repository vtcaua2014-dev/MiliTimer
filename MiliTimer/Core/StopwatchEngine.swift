import ActivityKit
import Foundation
import SwiftUI

@MainActor
final class StopwatchEngine: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published var displayMode: StopwatchDisplayMode = .automatic

    private let clock = ContinuousClock()
    private var anchorInstant: ContinuousClock.Instant?
    private var activityStartDate: Date?
    private var ticker: Timer?
    private var activity: Activity<StopwatchActivityAttributes>?

    func start() {
        guard !isRunning else { return }
        anchorInstant = clock.now
        activityStartDate = Date().addingTimeInterval(-elapsed)
        isRunning = true
        startTicker()
        startLiveActivity()
    }

    func pause() {
        guard isRunning else { return }
        updateElapsed()
        isRunning = false
        anchorInstant = nil
        activityStartDate = nil
        ticker?.invalidate()
        ticker = nil
        Task { await endLiveActivity() }
    }

    func reset() {
        pause()
        elapsed = 0
    }

    private func startTicker() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.updateElapsed() }
        }
        if let ticker { RunLoop.main.add(ticker, forMode: .common) }
    }

    private func updateElapsed() {
        guard isRunning, let anchorInstant else { return }
        let duration = anchorInstant.duration(to: clock.now).components
        elapsed = max(0, Double(duration.seconds) + Double(duration.attoseconds) / 1e18)
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = StopwatchActivityAttributes(displayMode: displayMode.rawValue)
        let state = StopwatchActivityAttributes.ContentState(
            startDate: activityStartDate ?? .now,
            isRunning: true
        )
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            // Stopwatch remains usable in-app if Live Activities are unavailable.
        }
    }

    private func endLiveActivity() async {
        guard let activity else { return }
        let finalState = StopwatchActivityAttributes.ContentState(startDate: .now, isRunning: false)
        await activity.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
        self.activity = nil
    }

    deinit { ticker?.invalidate() }
}

enum StopwatchDisplayMode: String, CaseIterable, Identifiable {
    case hms = "HMS"
    case milliseconds = "MS"
    case automatic = "AUTO"
    var id: String { rawValue }

    func formatted(_ interval: TimeInterval) -> String {
        let total = max(0, interval)
        let hours = Int(total) / 3600
        let minutes = (Int(total) % 3600) / 60
        let seconds = Int(total) % 60
        let millis = Int((total - floor(total)) * 1000)
        switch self {
        case .hms:
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        case .milliseconds:
            return String(format: "%02d:%02d.%03d", Int(total) / 60, seconds, millis)
        case .automatic:
            return hours > 0
                ? String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                : String(format: "%02d:%02d.%03d", Int(total) / 60, seconds, millis)
        }
    }
}
