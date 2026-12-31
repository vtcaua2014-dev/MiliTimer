import SwiftUI

struct StopwatchView: View {
    @EnvironmentObject private var stopwatch: StopwatchEngine

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("MILI").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(4)
                    Spacer()
                    Text("TIMER").font(.system(size: 13, weight: .medium, design: .rounded)).tracking(3).foregroundStyle(.white.opacity(0.45))
                }
                .foregroundStyle(.white)
                .padding(.top, 18)

                Spacer()
                TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !stopwatch.isRunning)) { _ in
                    Text(stopwatch.displayMode.formatted(stopwatch.elapsed))
                        .font(.system(size: 54, weight: .light, design: .monospaced))
                        .monospacedDigit()
                        .minimumScaleFactor(0.55)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 12)

                Text(stopwatch.isRunning ? "RUNNING" : "STOPWATCH")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(Color(red: 0.70, green: 0.58, blue: 1.0))
                    .padding(.top, 18)

                Spacer()
                HStack(spacing: 10) {
                    ForEach(StopwatchDisplayMode.allCases) { mode in
                        Button { stopwatch.displayMode = mode } label: {
                            Text(mode.rawValue)
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .tracking(1)
                                .foregroundStyle(stopwatch.displayMode == mode ? .black : .white.opacity(0.65))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(stopwatch.displayMode == mode ? Color.white : Color.white.opacity(0.07))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                HStack(spacing: 14) {
                    Button(action: stopwatch.reset) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(Color.white.opacity(0.09), in: Circle())
                    }
                    Button { stopwatch.isRunning ? stopwatch.pause() : stopwatch.start() } label: {
                        HStack(spacing: 10) {
                            Image(systemName: stopwatch.isRunning ? "pause.fill" : "play.fill")
                            Text(stopwatch.isRunning ? "PAUSAR" : "INICIAR").tracking(2)
                        }
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(Color.white, in: Capsule())
                    }
                }
                .buttonStyle(.plain)
                .padding(.top, 24)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 25)
        }
    }
}
