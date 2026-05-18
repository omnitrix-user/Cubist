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

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func startSession(type: SessionType, restingHR: Int? = nil) {
        let session = Session(
            type: type,
            startedAt: .now,
            restingHRAtStart: restingHR
        )
        modelContext.insert(session)
        saveContext()
        activeSession = session
        currentSolveIndex = 0
    }

    func commitSolve(
        rawTime: TimeInterval,
        scramble: String,
        penalty: Penalty,
        inspectionTime: TimeInterval?,
        hrTrace: [HRSnapshot] = []
    ) {
        guard let session = activeSession else { return }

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
            hrTrace: hrTrace
        )
        modelContext.insert(solve)
        session.solves.append(solve)
        currentSolveIndex += 1
        saveContext()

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
        session.endedAt = .now
        saveContext()
        recentlyCompletedSession = session
        activeSession = nil
        currentSolveIndex = 0
    }

    func discardActiveSession() {
        guard let session = activeSession else { return }
        modelContext.delete(session)
        saveContext()
        activeSession = nil
        currentSolveIndex = 0
    }

    func dismissSummary() {
        recentlyCompletedSession = nil
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("SessionManager save failed: \(error)")
        }
    }
}
