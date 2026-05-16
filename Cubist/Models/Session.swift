//
//  Session.swift
//  Cubist
//

import Foundation
import SwiftData

@Model
final class Session {
    @Attribute(.unique) var id: UUID
    var type: SessionType
    var startedAt: Date
    var endedAt: Date?
    var restingHRAtStart: Int?
    var notes: String?
    @Relationship(deleteRule: .cascade, inverse: \Solve.session)
    var solves: [Solve]
    var ambientHRSamples: [HRSnapshot]

    init(
        id: UUID = UUID(),
        type: SessionType,
        startedAt: Date,
        endedAt: Date? = nil,
        restingHRAtStart: Int? = nil,
        notes: String? = nil,
        solves: [Solve] = [],
        ambientHRSamples: [HRSnapshot] = []
    ) {
        self.id = id
        self.type = type
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.restingHRAtStart = restingHRAtStart
        self.notes = notes
        self.solves = solves
        self.ambientHRSamples = ambientHRSamples
    }
}
