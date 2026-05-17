//
//  TrainView.swift
//  Cubist
//

import SwiftUI

struct TrainView: View {
    @StateObject private var engine = TimerEngine()
    @State private var currentScramble = ""
    @State private var lastEffectiveTime: TimeInterval?

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack(alignment: .top) {
                    VStack(spacing: 0) {
                        scrambleSection
                        Spacer(minLength: CubistSpacing.m)
                        timeSection
                        Spacer(minLength: CubistSpacing.m)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack(spacing: 0) {
                        Spacer()
                        gestureZone
                            .frame(height: geometry.size.height * 0.6)
                    }
                }
                .background(CubistTheme.background)
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            if currentScramble.isEmpty {
                currentScramble = Scrambler.generate()
            }
        }
        .onChange(of: engine.state) { _, newState in
            if newState == .stopped {
                lastEffectiveTime = engine.effectiveTime
            }
        }
    }

    // MARK: - Scramble

    private var scrambleSection: some View {
        VStack(alignment: .leading, spacing: CubistSpacing.xs) {
            Text("SCRAMBLE")
                .cubistCaption()
                .foregroundStyle(CubistTheme.textTertiary)

            Text(currentScramble)
                .font(CubistTypography.mono)
                .foregroundStyle(CubistTheme.textPrimary)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, CubistSpacing.m)
        .padding(.top, CubistSpacing.m)
        .contentShape(Rectangle())
        .onTapGesture {
            guard engine.state == .idle else { return }
            currentScramble = Scrambler.generate()
        }
    }

    // MARK: - Time display

    private var timeSection: some View {
        VStack(spacing: CubistSpacing.s) {
            VStack(spacing: CubistSpacing.xs) {
                Text(mainTimeText)
                    .font(CubistTypography.displayLarge)
                    .foregroundStyle(mainTimeColor)
                    .monospacedDigit()
                    .contentTransition(.numericText())

                inspectionZoneHint
                stoppedPenaltyHint
            }

            Text(statusText)
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, CubistSpacing.m)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var inspectionZoneHint: some View {
        if engine.state == .inspecting || engine.state == .arming || engine.state == .armed {
            if engine.inspectionElapsed > 17 {
                Text("DNF zone")
                    .font(CubistTypography.caption)
                    .foregroundStyle(Color.red.opacity(0.9))
            } else if engine.inspectionElapsed > 15 {
                Text("+2 zone")
                    .font(CubistTypography.caption)
                    .foregroundStyle(CubistTheme.accent)
            }
        }
    }

    @ViewBuilder
    private var stoppedPenaltyHint: some View {
        if engine.state == .stopped, engine.inspectionPenalty != .none {
            Text(engine.inspectionPenalty == .dnf ? "DNF" : "+2")
                .font(CubistTypography.caption)
                .tracking(CubistTypography.captionTracking)
                .textCase(.uppercase)
                .foregroundStyle(
                    engine.inspectionPenalty == .dnf
                        ? Color.red.opacity(0.9)
                        : CubistTheme.accent
                )
        }
    }

  private var mainTimeText: String {
    switch engine.state {
    case .idle:
      if let lastEffectiveTime {
        return TimerEngine.format(lastEffectiveTime)
      }
      return "0.00"
    case .inspecting:
      return TimerEngine.formatInspectionCountdown(elapsed: engine.inspectionElapsed)
    case .arming, .armed:
      return "0.00"
    case .running:
      return TimerEngine.format(engine.displayTime)
    case .stopped:
      if engine.inspectionPenalty == .dnf {
        return "DNF"
      }
      if let effective = engine.effectiveTime {
        return TimerEngine.format(effective)
      }
      return "DNF"
    }
  }

  private var mainTimeColor: Color {
    switch engine.state {
    case .arming:
      Color.red.opacity(0.85)
    case .armed:
      Color.green.opacity(0.85)
    default:
      CubistTheme.textPrimary
    }
  }

  private var statusText: String {
    switch engine.state {
    case .idle:
      "Tap to start inspection"
    case .inspecting:
      "Hold to arm"
    case .arming:
      "Hold..."
    case .armed:
      "Release to start"
    case .running:
      "Tap to stop"
    case .stopped:
      "Tap for next scramble"
    }
  }

  // MARK: - Gesture zone

  private var gestureZone: some View {
    Color.clear
      .contentShape(Rectangle())
      .onTapGesture {
        handleGestureZoneTap()
      }
      .highPriorityGesture(holdGesture)
  }

  private var holdGesture: some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { _ in
        guard engine.state == .inspecting, !engine.isHolding else { return }
        engine.handleTouchDown()
      }
      .onEnded { _ in
        guard engine.state == .arming || engine.state == .armed else { return }
        engine.handleTouchUp()
      }
  }

  private func handleGestureZoneTap() {
    switch engine.state {
    case .idle:
      engine.startInspection()
    case .running:
      engine.handleTouchUp()
    case .stopped:
      engine.reset()
      currentScramble = Scrambler.generate()
    default:
      break
    }
  }
}

#Preview {
    TrainView()
        .preferredColorScheme(.dark)
}
