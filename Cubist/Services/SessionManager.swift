//
//  SessionManager.swift
//  Cubist
//

import Combine
import Foundation
import SwiftData

/// DNF beats +2 beats none.
func combinedPenalty(inspection: Penalty, manual: Penalty) -> Penalty {
    if inspection == .dnf || manual == .dnf { return .dnf }
    if inspection == .plusTwo || manual == .plusTwo { return .plusTwo }
    return .none
}

@MainActor
final class SessionManager: ObservableObject {
    @Published private(set) var activeSession: Session?
    @Published private(set) var currentSolveIndex = 0
    @Published private(set) var recentlyCompletedSession: Session?

    var phoneConnectivityManager: PhoneConnectivityManager?

    private let modelContext: ModelContext
    private var hrCancellable: AnyCancellable?
    private var isInSolve = false
    private var currentSolveHRTrace: [HRSnapshot] = []
    private var ambientHRBuffer: [HRSnapshot] = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func bindConnectivity(_ manager: PhoneConnectivityManager) {
        guard phoneConnectivityManager == nil else { return }
        phoneConnectivityManager = manager
        hrCancellable = manager.hrPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snapshot in
                self?.appendHR(snapshot)
            }
    }

    func setInSolve(_ flag: Bool) {
        isInSolve = flag
    }

    func resetCurrentSolveTrace() {
        currentSolveHRTrace = []
    }

    func startSession(type: SessionType, restingHR: Int? = nil) {
        ambientHRBuffer = []
        currentSolveHRTrace = []
        isInSolve = false

        let session = Session(
            type: type,
            startedAt: .now,
            restingHRAtStart: restingHR
        )
        modelContext.insert(session)
        saveContext()
        activeSession = session
        currentSolveIndex = 0
        phoneConnectivityManager?.sendSessionStart()
    }

    func commitSolve(
        rawTime: TimeInterval,
        scramble: String,
        penalty: Penalty,
        inspectionTime: TimeInterval?,
        hrTrace: [HRSnapshot] = []
    ) {
        guard let session = activeSession else { return }

        let trace = currentSolveHRTrace
        resetCurrentSolveTrace()

        let endedAt = Date.now
        let solve = Solve(
            session: session,
            index: currentSolveIndex,
            scramble: scramble,
            startedAt: endedAt.addingTimeInterval(-rawTime),
            endedAt: endedAt,
            rawTime: rawTime,
            penalty: penalty,
            inspectionTime: inspectionTime,
            hrTrace: trace
        )
        modelContext.insert(solve)
        session.solves.append(solve)
        currentSolveIndex += 1
        saveContext()

        _ = hrTrace

        if session.type == .mockComp, currentSolveIndex == 5 {
            endSession()
        }
    }

    func endSession() {
        guard let session = activeSession else { return }
        if session.solves.isEmpty {
            discardActiveSession()
            return
        }
        session.ambientHRSamples = ambientHRBuffer
        ambientHRBuffer = []
        session.endedAt = .now
        saveContext()
        recentlyCompletedSession = session
        activeSession = nil
        currentSolveIndex = 0
        isInSolve = false
        phoneConnectivityManager?.sendSessionEnd()
    }

    func discardActiveSession() {
        guard let session = activeSession else { return }
        modelContext.delete(session)
        saveContext()
        activeSession = nil
        currentSolveIndex = 0
        isInSolve = false
        ambientHRBuffer = []
        currentSolveHRTrace = []
        phoneConnectivityManager?.sendSessionEnd()
    }

    func dismissSummary() {
        recentlyCompletedSession = nil
    }

    private func appendHR(_ snapshot: HRSnapshot) {
        if isInSolve {
            currentSolveHRTrace.append(snapshot)
        } else {
            ambientHRBuffer.append(snapshot)
        }
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("SessionManager save failed: \(error)")
        }
    }
}
