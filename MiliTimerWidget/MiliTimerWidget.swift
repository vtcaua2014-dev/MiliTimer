import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MiliTimerWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: StopwatchActivityAttributes.self) { context in
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("MILI TIMER")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.purple)
                    timerText(context.state, mode: context.attributes.displayMode)
                        .font(.system(size: 25, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white)
                }
                Spacer()
                Text(context.state.isRunning ? "RUNNING" : "PAUSED")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding()
            .activityBackgroundTint(.black)
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("MILI")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.isRunning ? "ON" : "OFF")
                        .font(.caption2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    timerText(context.state, mode: context.attributes.displayMode)
                        .font(.system(size: 28, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white)
                }
            } compactLeading: {
                Image(systemName: "stopwatch").foregroundStyle(.purple)
            } compactTrailing: {
                timerText(context.state, mode: context.attributes.displayMode)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .frame(maxWidth: 58)
            } minimal: {
                Image(systemName: "stopwatch").foregroundStyle(.purple)
            }
            .keylineTint(.purple)
        }
    }

    @ViewBuilder
    private func timerText(
        _ state: StopwatchActivityAttributes.ContentState,
        mode: String
    ) -> some View {
        if state.isRunning {
            Text(timerInterval: state.startDate...Date.distantFuture, countsDown: false)
                .monospacedDigit()
        } else {
            Text(formatted(state.elapsedWhenPaused, mode: mode))
                .monospacedDigit()
        }
    }

    private func formatted(_ interval: TimeInterval, mode: String) -> String {
        let seconds = max(0, Int(interval))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainder = seconds % 60
        let millis = Int((interval - floor(interval)) * 1000)
        switch mode {
        case "HMS":
            return String(format: "%02d:%02d:%02d", hours, minutes, remainder)
        case "MS":
            return String(format: "%02d:%02d.%03d", seconds / 60, remainder, millis)
        default:
            return hours > 0
                ? String(format: "%02d:%02d:%02d", hours, minutes, remainder)
                : String(format: "%02d:%02d.%03d", seconds / 60, remainder, millis)
        }
    }
}
