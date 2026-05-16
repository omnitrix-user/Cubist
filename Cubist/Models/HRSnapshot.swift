//
//  HRSnapshot.swift
//  Cubist
//

import Foundation

struct HRSnapshot: Codable, Hashable, Sendable {
    var timestamp: Date
    var bpm: Int
}
