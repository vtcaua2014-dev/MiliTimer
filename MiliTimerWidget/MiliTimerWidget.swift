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
                    timerText(context.state)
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
                    Text("MILI").font(.caption.bold()).foregroundStyle(.purple)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.isRunning ? "ON" : "OFF").font(.caption2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    timerText(context.state)
                        .font(.system(size: 28, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white)
                }
            } compactLeading: {
                Image(systemName: "stopwatch").foregroundStyle(.purple)
            } compactTrailing: {
                timerText(context.state)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .frame(maxWidth: 48)
            } minimal: {
                Image(systemName: "stopwatch").foregroundStyle(.purple)
            }
            .keylineTint(.purple)
        }
    }

    @ViewBuilder
    private func timerText(_ state: StopwatchActivityAttributes.ContentState) -> some View {
        if state.isRunning {
            Text(timerInterval: state.startDate...Date.distantFuture, countsDown: false)
                .monospacedDigit()
        } else {
            Text("PAUSED")
        }
    }
}
