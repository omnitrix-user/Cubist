//
//  SessionType.swift
//  Cubist
//

import Foundation

enum SessionType: String, Codable, CaseIterable, Sendable {
    case pbAttempt
    case mockComp

    var displayName: String {
        switch self {
        case .pbAttempt: "PB Attempt"
        case .mockComp: "Mock Comp"
        }
    }

    var intent: String {
        switch self {
        case .pbAttempt:
            "Calm, fresh, no pressure. Take your time."
        case .mockComp:
            "Five solves with judging delays. Pressure on."
        }
    }

    var fixedSolveCount: Int? {
        switch self {
        case .pbAttempt: nil
        case .mockComp: 5
        }
    }

    var enforcesWCADelays: Bool {
        switch self {
        case .pbAttempt: false
        case .mockComp: true
        }
    }
}
