//
//  WatchContentView.swift
//  Cubist Watch App Watch App
//

import Combine
import SwiftUI

private enum WatchTheme {
    static let background = Color.black
    static let accent = Color(red: 245 / 255, green: 166 / 255, blue: 35 / 255)
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)
}

struct WatchContentView: View {
    @EnvironmentObject private var watchConnectivity: WatchConnectivityManager
    @EnvironmentObject private var hrWorkout: HRWorkoutManager

    @State private var pulse = false

    private let pulseTimer = Timer.publish(every: 0.8, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if watchConnectivity.isSessionActive {
                activeSessionView
            } else {
                idleView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WatchTheme.background)
        .onReceive(pulseTimer) { _ in
            guard watchConnectivity.isSessionActive, hrWorkout.currentHR != nil else { return }
            withAnimation(.easeInOut(duration: 0.8)) {
                pulse.toggle()
            }
        }
    }

    private var idleView: some View {
        VStack(spacing: 8) {
            Image(systemName: "applewatch.radiowaves.left.and.right")
                .font(.system(size: 36))
                .foregroundStyle(WatchTheme.accent)

            Text("Open a session on iPhone")
                .font(.caption)
                .foregroundStyle(WatchTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var activeSessionView: some View {
        VStack(spacing: 6) {
            Text("SESSION")
                .font(.caption2.weight(.medium))
                .tracking(0.6)
                .textCase(.uppercase)
                .foregroundStyle(WatchTheme.accent)

            Image(systemName: "heart.fill")
                .font(.system(size: 32))
                .foregroundStyle(Color.red.opacity(0.85))
                .scaleEffect(hrWorkout.currentHR != nil && pulse ? 1.08 : 1.0)

            if let bpm = hrWorkout.currentHR {
                Text("\(bpm)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()

                Text("bpm")
                    .font(.caption2)
                    .foregroundStyle(WatchTheme.textTertiary)
            } else {
                Text("—")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("bpm")
                    .font(.caption2)
                    .foregroundStyle(WatchTheme.textTertiary)
            }
        }
        .padding()
    }
}

#Preview {
    WatchContentView()
        .environmentObject(WatchConnectivityManager())
        .environmentObject(HRWorkoutManager())
}
