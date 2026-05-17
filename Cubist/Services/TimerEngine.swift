//
//  TimerEngine.swift
//  Cubist
//

import Combine
import Foundation

enum TimerState: Equatable, Sendable {
    case idle
    case inspecting
    case arming
    case armed
    case running
    case stopped
}

@MainActor
final class TimerEngine: ObservableObject {
  static let armDuration: TimeInterval = 0.55
  static let inspectionNoneMax: TimeInterval = 15.0
  static let inspectionPlusTwoMax: TimeInterval = 17.0
  static let tickInterval: TimeInterval = 0.033

  @Published private(set) var state: TimerState = .idle
  @Published private(set) var displayTime: TimeInterval = 0
  @Published private(set) var inspectionElapsed: TimeInterval = 0
  @Published private(set) var inspectionPenalty: Penalty = .none
  @Published private(set) var isHolding = false
  @Published private(set) var holdProgress: Double = 0
  @Published private(set) var finalSolveTime: TimeInterval?
  @Published private(set) var effectiveTime: TimeInterval?

  private var tickCancellable: AnyCancellable?
  private var inspectionStartDate: Date?
  private var armStartDate: Date?
  private var solveStartDate: Date?

  // MARK: - Public API

  func startInspection() {
    guard state == .idle else { return }
    resetValues()
    state = .inspecting
    inspectionStartDate = Date()
    startTicking()
    refreshFromClock()
  }

  func handleTouchDown() {
    guard state == .inspecting else { return }
    state = .arming
    armStartDate = Date()
    isHolding = true
    holdProgress = 0
    refreshFromClock()
  }

  func handleTouchUp() {
    switch state {
    case .arming:
      if holdDuration() < Self.armDuration {
        cancelArming()
      } else {
        beginSolveOrDNF()
      }
    case .armed:
      beginSolveOrDNF()
    case .running:
      endSolve()
    default:
      break
    }
  }

  func reset() {
    stopTicking()
    resetValues()
    state = .idle
  }

  // MARK: - Formatting

  /// Solve display: `8.42`, `23.18`, or `1:08.45`.
  static func format(_ time: TimeInterval) -> String {
    let t = max(0, time)
    if t >= 60 {
      let minutes = Int(t) / 60
      let seconds = t - TimeInterval(minutes * 60)
      return String(format: "%d:%05.2f", minutes, seconds)
    }
    if t < 10 {
      return String(format: "%.2f", t)
    }
    return String(format: "%.2f", t)
  }

  /// Inspection countdown: whole seconds remaining, rounded down (`15` … `0`).
  static func formatInspectionCountdown(elapsed: TimeInterval) -> String {
    let remaining = max(0, 15 - Int(floor(elapsed)))
    return "\(remaining)"
  }

  // MARK: - Inspection penalty

  static func penalty(for inspectionElapsed: TimeInterval) -> Penalty {
    if inspectionElapsed <= inspectionNoneMax { return .none }
    if inspectionElapsed <= inspectionPlusTwoMax { return .plusTwo }
    return .dnf
  }

  // MARK: - Private

  private func resetValues() {
    displayTime = 0
    inspectionElapsed = 0
    inspectionPenalty = .none
    isHolding = false
    holdProgress = 0
    finalSolveTime = nil
    effectiveTime = nil
    inspectionStartDate = nil
    armStartDate = nil
    solveStartDate = nil
  }

  private func startTicking() {
    stopTicking()
    tickCancellable = Timer.publish(every: Self.tickInterval, on: .main, in: .common)
      .autoconnect()
      .sink { [weak self] _ in
        self?.onTick()
      }
  }

  private func stopTicking() {
    tickCancellable?.cancel()
    tickCancellable = nil
  }

  private func onTick() {
    refreshFromClock()
    promoteArmingToArmedIfNeeded()
  }

  private func refreshFromClock() {
    let now = Date()

    if let inspectionStart = inspectionStartDate,
      state == .inspecting || state == .arming || state == .armed
    {
      inspectionElapsed = now.timeIntervalSince(inspectionStart)
    }

    switch state {
    case .inspecting, .arming, .armed:
      displayTime = inspectionCountdownRemaining
    case .running:
      if let solveStart = solveStartDate {
        displayTime = now.timeIntervalSince(solveStart)
      }
    case .stopped:
      displayTime = finalSolveTime ?? 0
    case .idle:
      displayTime = 0
    }

    if state == .arming, let armStart = armStartDate {
      let held = now.timeIntervalSince(armStart)
      holdProgress = min(1, held / Self.armDuration)
    } else if state == .armed {
      holdProgress = 1
    }
  }

  private var inspectionCountdownRemaining: TimeInterval {
    TimeInterval(max(0, 15 - Int(floor(inspectionElapsed))))
  }

  private func promoteArmingToArmedIfNeeded() {
    guard state == .arming, let armStart = armStartDate else { return }
    let held = Date().timeIntervalSince(armStart)
    guard held >= Self.armDuration else { return }
    state = .armed
    inspectionPenalty = Self.penalty(for: inspectionElapsed)
    holdProgress = 1
  }

  private func holdDuration() -> TimeInterval {
    guard let armStart = armStartDate else { return 0 }
    return Date().timeIntervalSince(armStart)
  }

  private func cancelArming() {
    state = .inspecting
    isHolding = false
    holdProgress = 0
    armStartDate = nil
    refreshFromClock()
  }

  private func beginSolveOrDNF() {
    isHolding = false
    holdProgress = 0
    armStartDate = nil

    inspectionPenalty = Self.penalty(for: inspectionElapsed)

    if inspectionPenalty == .dnf {
      state = .stopped
      finalSolveTime = 0
      solveStartDate = nil
      updateEffectiveTime()
      refreshFromClock()
      stopTicking()
      return
    }

    state = .running
    solveStartDate = Date()
    refreshFromClock()
  }

  private func endSolve() {
    guard state == .running, let solveStart = solveStartDate else { return }
    finalSolveTime = Date().timeIntervalSince(solveStart)
    state = .stopped
    isHolding = false
    holdProgress = 0
    solveStartDate = nil
    updateEffectiveTime()
    refreshFromClock()
    stopTicking()
  }

  private func updateEffectiveTime() {
    guard let final = finalSolveTime else {
      effectiveTime = nil
      return
    }
    switch inspectionPenalty {
    case .none:
      effectiveTime = final
    case .plusTwo:
      effectiveTime = final + 2
    case .dnf:
      effectiveTime = nil
    }
  }
}
