//
//  Session+Computed.swift
//  Cubist
//

import Foundation

extension Session {
    var orderedSolves: [Solve] {
        solves.sorted { $0.index < $1.index }
    }

    var best: TimeInterval? {
        orderedSolves.compactMap(\.effectiveTime).min()
    }

    var mean: TimeInterval? {
        let times = orderedSolves.compactMap(\.effectiveTime)
        guard !times.isEmpty else { return nil }
        return times.reduce(0, +) / Double(times.count)
    }

    var ao5: TimeInterval? {
        wcaTrimmedAverage(solveCount: 5)
    }

    var ao12: TimeInterval? {
        wcaTrimmedAverage(solveCount: 12)
    }

    var mo3: TimeInterval? {
        let recent = Array(orderedSolves.suffix(3))
        guard recent.count == 3 else { return nil }
        if recent.contains(where: { $0.penalty == .dnf }) { return nil }
        let times = recent.compactMap(\.effectiveTime)
        guard times.count == 3 else { return nil }
        return times.reduce(0, +) / 3
    }

    var standardDeviation: TimeInterval? {
        let times = orderedSolves.compactMap(\.effectiveTime)
        guard times.count >= 2 else { return nil }
        let avg = times.reduce(0, +) / Double(times.count)
        let sumSquaredDiff = times.reduce(0) { $0 + ($1 - avg) * ($1 - avg) }
        return sqrt(sumSquaredDiff / Double(times.count - 1))
    }

    /// WCA trimmed average: last *n* solves, drop best and worst; nil if more than one DNF.
    private func wcaTrimmedAverage(solveCount: Int) -> TimeInterval? {
        let recent = Array(orderedSolves.suffix(solveCount))
        guard recent.count == solveCount else { return nil }

        let dnfCount = recent.filter { $0.penalty == .dnf }.count
        if dnfCount > 1 { return nil }

        let rankingTimes = recent.map { solve -> TimeInterval in
            solve.effectiveTime ?? .infinity
        }
        let sortedIndices = rankingTimes.indices.sorted { rankingTimes[$0] < rankingTimes[$1] }
        let keptIndices = sortedIndices.dropFirst().dropLast()
        let kept = keptIndices.map { recent[$0] }

        if kept.contains(where: { $0.penalty == .dnf }) { return nil }

        let times = kept.compactMap(\.effectiveTime)
        guard times.count == solveCount - 2 else { return nil }
        return times.reduce(0, +) / Double(times.count)
    }
}
