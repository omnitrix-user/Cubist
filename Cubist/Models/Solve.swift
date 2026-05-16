//
//  Solve.swift
//  Cubist
//

import Foundation
import SwiftData

@Model
final class Solve {
    @Attribute(.unique) var id: UUID
    var session: Session?
    var index: Int
    var scramble: String
    var startedAt: Date
    var endedAt: Date
    var rawTime: TimeInterval
    var penalty: Penalty
    var inspectionTime: TimeInterval?
    var comment: String?
    var hrTrace: [HRSnapshot]

    init(
        id: UUID = UUID(),
        session: Session? = nil,
        index: Int,
        scramble: String,
        startedAt: Date,
        endedAt: Date,
        rawTime: TimeInterval,
        penalty: Penalty = .none,
        inspectionTime: TimeInterval? = nil,
        comment: String? = nil,
        hrTrace: [HRSnapshot] = []
    ) {
        self.id = id
        self.session = session
        self.index = index
        self.scramble = scramble
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.rawTime = rawTime
        self.penalty = penalty
        self.inspectionTime = inspectionTime
        self.comment = comment
        self.hrTrace = hrTrace
    }
}
