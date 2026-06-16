//
//  TrainView.swift
//  Cubist
//

import SwiftData
import SwiftUI

struct TrainView: View {
    @EnvironmentObject private var sessionManager: SessionManager
    @EnvironmentObject private var connectivityManager: PhoneConnectivityManager
    @Query(sort: \Session.startedAt, order: .reverse) private var allSessions: [Session]

    @StateObject private var engine = TimerEngine()
    @State private var currentScramble = ""
    @State private var lastEffectiveTime: TimeInterval?
    @State private var manualPenalty: Penalty = .none

    var body: some View {
        NavigationStack {
            Group {
                if sessionManager.activeSession != nil {
                    activeSessionTimerView
                } else {
                    sessionPickerView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(CubistTheme.background)
            .navigationBarHidden(true)
        }
        .sheet(item: summarySheetBinding) { session in
            SessionSummaryView(session: session)
                .environmentObject(sessionManager)
        }
        .onAppear {
            if sessionManager.activeSession != nil, currentScramble.isEmpty {
                currentScramble = Scrambler.generate()
            }
        }
        .onChange(of: engine.state) { _, newState in
            switch newState {
            case .running:
                sessionManager.resetCurrentSolveTrace()
                sessionManager.setInSolve(true)
            case .stopped:
                lastEffectiveTime = engine.effectiveTime
                manualPenalty = .none
                sessionManager.setInSolve(false)
            default:
                break
            }
        }
    }

    private var summarySheetBinding: Binding<Session?> {
        Binding(
            get: { sessionManager.recentlyCompletedSession },
            set: { newValue in
                if newValue == nil {
                    sessionManager.dismissSummary()
                }
            }
        )
    }

    // MARK: - State A: Session picker

    private var sessionPickerView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CubistSpacing.m) {
                Text("Train")
                    .font(CubistTypography.displayMedium)
                    .foregroundStyle(CubistTheme.textPrimary)

                Text("Pick a session to begin.")
                    .font(CubistTypography.body)
                    .foregroundStyle(CubistTheme.textSecondary)

                sessionTypeCard(type: .pbAttempt) {
                    sessionManager.startSession(type: .pbAttempt)
                }

                sessionTypeCard(type: .mockComp) {
                    sessionManager.startSession(type: .mockComp)
                }

                if !recentCompletedSessions.isEmpty {
                    Text("RECENT")
                        .cubistCaption()
                        .foregroundStyle(CubistTheme.textTertiary)
                        .padding(.top, CubistSpacing.s)

                    ForEach(recentCompletedSessions) { session in
                        recentSessionRow(session)
                    }
                }
            }
            .padding(.horizontal, CubistSpacing.xl)
            .padding(.top, CubistSpacing.m)
            .padding(.bottom, CubistSpacing.xxl)
        }
    }

    private var recentCompletedSessions: [Session] {
        Array(
            allSessions
                .filter { $0.endedAt != nil && !$0.solves.isEmpty }
                .prefix(2)
        )
    }

    private func sessionTypeCard(type: SessionType, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: CubistSpacing.s) {
                Text(type.displayName)
                    .font(CubistTypography.displaySmall)
                    .foregroundStyle(CubistTheme.accent)

                Text(type.intent)
                    .font(CubistTypography.body)
                    .foregroundStyle(CubistTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cubistCard()
        }
        .buttonStyle(.plain)
    }

    private func recentSessionRow(_ session: Session) -> some View {
        HStack {
            Text(session.type.displayName)
                .font(CubistTypography.bodyLarge)
                .foregroundStyle(CubistTheme.textPrimary)

            Spacer()

            Text(session.startedAt, format: .relative(presentation: .named))
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.textSecondary)

            Text(bestTimeLabel(for: session))
                .font(CubistTypography.mono)
                .foregroundStyle(CubistTheme.accent)
        }
        .padding(.vertical, CubistSpacing.xs)
    }

    private func bestTimeLabel(for session: Session) -> String {
        guard let best = session.best else { return "—" }
        return TimerEngine.format(best)
    }

    // MARK: - State B: Active session timer

    private var activeSessionTimerView: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    sessionHeaderBar
                    scrambleSection
                    Spacer(minLength: CubistSpacing.m)
                    timeSection
                    if engine.state == .stopped {
                        solveActionButtons
                            .padding(.horizontal, CubistSpacing.m)
                            .padding(.bottom, CubistSpacing.s)
                    }
                    Spacer(minLength: CubistSpacing.m)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 0) {
                    Spacer()
                    gestureZone
                        .frame(height: geometry.size.height * 0.6)
                }
            }
        }
        .onAppear {
            sessionManager.bindConnectivity(connectivityManager)
            if currentScramble.isEmpty {
                currentScramble = Scrambler.generate()
            }
        }
    }

    private var sessionHeaderBar: some View {
        HStack {
            if let session = sessionManager.activeSession {
                Text(session.type.displayName)
                    .cubistCaption()
                    .foregroundStyle(CubistTheme.accent)

                Spacer()

                Text(solveCounterLabel(for: session))
                    .font(CubistTypography.caption)
                    .foregroundStyle(CubistTheme.textSecondary)

                liveHRReadout

                Button("End") {
                    sessionManager.endSession()
                    engine.reset()
                    manualPenalty = .none
                }
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.textSecondary)
            }
        }
        .padding(.horizontal, CubistSpacing.m)
        .padding(.top, CubistSpacing.m)
        .padding(.bottom, CubistSpacing.xs)
    }

    private var liveHRReadout: some View {
        Group {
            if let bpm = connectivityManager.lastReceivedHR,
               let receivedAt = connectivityManager.lastReceivedAt,
               Date().timeIntervalSince(receivedAt) < 5
            {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.red.opacity(0.85))
                    Text("\(bpm)")
                        .font(CubistTypography.caption)
                        .foregroundStyle(CubistTheme.textPrimary)
                }
            } else {
                Text("♥ —")
                    .font(CubistTypography.caption)
                    .foregroundStyle(CubistTheme.textTertiary)
            }
        }
    }

    private func solveCounterLabel(for session: Session) -> String {
        let index = sessionManager.currentSolveIndex + 1
        switch session.type {
        case .pbAttempt:
            return "Solve \(index)"
        case .mockComp:
            return "\(index) / 5"
        }
    }

  private var solveActionButtons: some View {
    HStack(spacing: CubistSpacing.s) {
      penaltyPill(
        title: "+2",
        isActive: manualPenalty == .plusTwo,
        activeFill: CubistTheme.accent
      ) {
        manualPenalty = manualPenalty == .plusTwo ? .none : .plusTwo
      }

      penaltyPill(
        title: "DNF",
        isActive: manualPenalty == .dnf,
        activeFill: Color.red.opacity(0.85)
      ) {
        manualPenalty = manualPenalty == .dnf ? .none : .dnf
      }

      Button(action: commitSolveAndContinue) {
        Text("Next")
          .font(CubistTypography.caption)
          .foregroundStyle(CubistTheme.background)
          .frame(maxWidth: .infinity)
          .padding(.vertical, CubistSpacing.s)
          .background(CubistTheme.accent, in: Capsule())
      }
      .buttonStyle(.plain)
    }
  }

  private func penaltyPill(
    title: String,
    isActive: Bool,
    activeFill: Color,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Text(title)
        .font(CubistTypography.caption)
        .foregroundStyle(isActive ? CubistTheme.background : CubistTheme.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, CubistSpacing.s)
        .background(
          isActive ? activeFill : CubistTheme.surface,
          in: Capsule()
        )
    }
    .buttonStyle(.plain)
  }

  private func commitSolveAndContinue() {
    let finalPenalty = combinedPenalty(
      inspection: engine.inspectionPenalty,
      manual: manualPenalty
    )
    sessionManager.commitSolve(
      rawTime: engine.finalSolveTime ?? 0,
      scramble: currentScramble,
      penalty: finalPenalty,
      inspectionTime: engine.inspectionElapsed
    )
    manualPenalty = .none
    engine.reset()
    currentScramble = Scrambler.generate()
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
        if engine.state == .stopped {
            let displayPenalty = combinedPenalty(
                inspection: engine.inspectionPenalty,
                manual: manualPenalty
            )
            if displayPenalty != .none {
                Text(displayPenalty == .dnf ? "DNF" : "+2")
                    .font(CubistTypography.caption)
                    .tracking(CubistTypography.captionTracking)
                    .textCase(.uppercase)
                    .foregroundStyle(
                        displayPenalty == .dnf
                            ? Color.red.opacity(0.9)
                            : CubistTheme.accent
                    )
            }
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
      guard let display = stoppedDisplayTime else { return "DNF" }
      return TimerEngine.format(display)
    }
  }

  private var stoppedDisplayTime: TimeInterval? {
    let penalty = combinedPenalty(
      inspection: engine.inspectionPenalty,
      manual: manualPenalty
    )
    guard let raw = engine.finalSolveTime else { return nil }
    switch penalty {
    case .dnf:
      return nil
    case .plusTwo:
      return raw + 2
    case .none:
      return raw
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
      "Set penalty, then tap Next"
    }
  }

  // MARK: - Gesture zone

    private var gestureZone: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(unifiedGesture)
            .allowsHitTesting(engine.state != .stopped)
    }

  private var unifiedGesture: some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { _ in
        if engine.state == .inspecting, !engine.isHolding {
          engine.handleTouchDown()
        }
      }
      .onEnded { _ in
        switch engine.state {
        case .idle:
          engine.startInspection()
        case .arming, .armed:
          engine.handleTouchUp()
        case .running:
          engine.handleTouchUp()
        default:
          break
        }
      }
  }
}

#Preview("Picker") {
    let container = try! ModelContainer(
        for: Session.self, Solve.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    return TrainView()
        .preferredColorScheme(.dark)
        .modelContainer(container)
        .environmentObject(SessionManager(modelContext: ModelContext(container)))
        .environmentObject(PhoneConnectivityManager())
}
