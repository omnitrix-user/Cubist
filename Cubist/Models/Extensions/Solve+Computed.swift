//
//  Solve+Computed.swift
//  Cubist
//

import Foundation

extension Solve {
    var effectiveTime: TimeInterval? {
        switch penalty {
        case .none:
            rawTime
        case .plusTwo:
            rawTime + 2
        case .dnf:
            nil
        }
    }

    var meanHR: Double? {
        guard !hrTrace.isEmpty else { return nil }
        let total = hrTrace.reduce(0) { $0 + $1.bpm }
        return Double(total) / Double(hrTrace.count)
    }

    var peakHR: Int? {
        hrTrace.map(\.bpm).max()
    }

    var hadPressureSpike: Bool {
        let bpms = hrTrace.map(\.bpm)
        guard let minimum = bpms.min(), let peak = bpms.max() else { return false }
        return peak - minimum > 15
    }
}
