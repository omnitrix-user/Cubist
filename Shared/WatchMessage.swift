//
//  WatchMessage.swift
//  Cubist (iOS + watchOS)
//

import Foundation

struct WatchMessage {
    static let sessionStartKey = "sessionStart"
    static let sessionEndKey = "sessionEnd"
    static let hrSampleKey = "hrSample"
    private static let typeKey = "type"

    static func encodeHRSample(bpm: Int, timestamp: Date) -> [String: Any] {
        [
            typeKey: hrSampleKey,
            "bpm": bpm,
            "ts": timestamp.timeIntervalSince1970,
        ]
    }

    static func decodeHRSample(from dict: [String: Any]) -> (bpm: Int, timestamp: Date)? {
        guard let type = dict[typeKey] as? String, type == hrSampleKey else { return nil }
        let bpm: Int?
        if let value = dict["bpm"] as? Int {
            bpm = value
        } else if let value = dict["bpm"] as? Double {
            bpm = Int(value)
        } else {
            bpm = nil
        }
        guard let bpm,
              let interval = dict["ts"] as? TimeInterval ?? (dict["ts"] as? Double)
        else { return nil }
        return (bpm, Date(timeIntervalSince1970: interval))
    }

    static func encodeSessionStart() -> [String: Any] {
        [typeKey: sessionStartKey]
    }

    static func encodeSessionEnd() -> [String: Any] {
        [typeKey: sessionEndKey]
    }

    static func isSessionStart(_ dict: [String: Any]) -> Bool {
        dict[typeKey] as? String == sessionStartKey
    }

    static func isSessionEnd(_ dict: [String: Any]) -> Bool {
        dict[typeKey] as? String == sessionEndKey
    }
}
