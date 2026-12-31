import ActivityKit
import Foundation
import SwiftUI

@MainActor
final class StopwatchEngine: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published var displayMode: StopwatchDisplayMode = .automatic {
        didSet { updateLiveActivity() }
    }

    private let clock = ContinuousClock()
    private var anchorInstant: ContinuousClock.Instant?
    private var accumulatedElapsed: TimeInterval = 0
    private var ticker: Timer?
    private var activity: Activity<StopwatchActivityAttributes>?

    func start() {
        guard !isRunning else { return }
        anchorInstant = clock.now
        isRunning = true
        startTicker()

        let startDate = Date().addingTimeInterval(-accumulatedElapsed)
        let state = StopwatchActivityAttributes.ContentState(
            startDate: startDate,
            elapsedWhenPaused: accumulatedElapsed,
            isRunning: true,
            displayMode: displayMode.rawValue
        )

        if let existing = activity ?? Activity<StopwatchActivityAttributes>.activities.first {
            activity = existing
            Task { await existing.update(ActivityContent(state: state, staleDate: nil)) }
        } else {
            startLiveActivity(with: state)
        }
    }

    func pause() {
        guard isRunning else { return }
        updateElapsed()
        accumulatedElapsed = elapsed
        isRunning = false
        anchorInstant = nil
        ticker?.invalidate()
        ticker = nil

        let state = StopwatchActivityAttributes.ContentState(
            startDate: Date(),
            elapsedWhenPaused: accumulatedElapsed,
            isRunning: false,
            displayMode: displayMode.rawValue
        )
        if let activity {
            Task { await activity.update(ActivityContent(state: state, staleDate: nil)) }
        }
    }

    func reset() {
        if isRunning { pause() }
        elapsed = 0
        accumulatedElapsed = 0
        anchorInstant = nil
        if let activity {
            Task {
                await activity.end(
                    ActivityContent(
                        state: StopwatchActivityAttributes.ContentState(
                            startDate: .now,
                            elapsedWhenPaused: 0,
                            isRunning: false,
                            displayMode: displayMode.rawValue
                        ),
                        staleDate: nil
                    ),
                    dismissalPolicy: .immediate
                )
                self.activity = nil
            }
        }
    }

    private func startTicker() {
        ticker?.invalidate()
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.updateElapsed() }
        }
        ticker = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func updateElapsed() {
        guard isRunning, let anchorInstant else { return }
        let duration = anchorInstant.duration(to: clock.now).components
        let sinceResume = Double(duration.seconds) + Double(duration.attoseconds) / 1e18
        elapsed = accumulatedElapsed + max(0, sinceResume)
    }

    private func startLiveActivity(with state: StopwatchActivityAttributes.ContentState) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = StopwatchActivityAttributes()
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            // The in-app stopwatch remains available when Live Activities are disabled.
        }
    }

    private func updateLiveActivity() {
        guard let activity else { return }
        let state = StopwatchActivityAttributes.ContentState(
            startDate: Date().addingTimeInterval(-elapsed),
            elapsedWhenPaused: elapsed,
            isRunning: isRunning,
            displayMode: displayMode.rawValue
        )
        Task { await activity.update(ActivityContent(state: state, staleDate: nil)) }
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
        let wholeSeconds = Int(total)
        let hours = wholeSeconds / 3600
        let minutes = (wholeSeconds % 3600) / 60
        let seconds = wholeSeconds % 60
        let millis = Int((total - floor(total)) * 1000)

        switch self {
        case .hms:
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        case .milliseconds:
            return String(format: "%02d:%02d.%03d", wholeSeconds / 60, seconds, millis)
        case .automatic:
            return hours > 0
                ? String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                : String(format: "%02d:%02d.%03d", wholeSeconds / 60, seconds, millis)
        }
    }
}
