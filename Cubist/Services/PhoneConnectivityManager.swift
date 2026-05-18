//
//  PhoneConnectivityManager.swift
//  Cubist
//

import Combine
import Foundation
import WatchConnectivity

@MainActor
final class PhoneConnectivityManager: NSObject, ObservableObject {
    @Published private(set) var isWatchReachable = false
    @Published private(set) var lastReceivedHR: Int?
    @Published private(set) var lastReceivedAt: Date?

    let hrPublisher = PassthroughSubject<HRSnapshot, Never>()

    private let session: WCSession

    override init() {
        session = WCSession.default
        super.init()
        guard WCSession.isSupported() else { return }
        session.delegate = self
        session.activate()
    }

    func sendSessionStart() {
        send(WatchMessage.encodeSessionStart())
    }

    func sendSessionEnd() {
        send(WatchMessage.encodeSessionEnd())
    }

    private func send(_ message: [String: Any]) {
        guard WCSession.isSupported() else { return }
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil) { error in
                #if DEBUG
                print("PhoneConnectivity sendMessage failed: \(error.localizedDescription)")
                #endif
            }
        } else {
            session.transferUserInfo(message)
        }
    }

    private func handleIncoming(_ message: [String: Any]) {
        if let sample = WatchMessage.decodeHRSample(from: message) {
            let snapshot = HRSnapshot(timestamp: sample.timestamp, bpm: sample.bpm)
            lastReceivedHR = sample.bpm
            lastReceivedAt = sample.timestamp
            hrPublisher.send(snapshot)
        }
    }
}

extension PhoneConnectivityManager: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        Task { @MainActor in
            isWatchReachable = session.isReachable
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            isWatchReachable = session.isReachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in
            handleIncoming(message)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        Task { @MainActor in
            handleIncoming(userInfo)
        }
    }
}
