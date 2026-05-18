//
//  WatchConnectivityManager.swift
//  Cubist Watch App Watch App
//

import Combine
import Foundation
import WatchConnectivity

@MainActor
final class WatchConnectivityManager: NSObject, ObservableObject {
    @Published private(set) var isSessionActive = false

    weak var hrWorkoutManager: HRWorkoutManager?

    private let session: WCSession

    override init() {
        session = WCSession.default
        super.init()
        guard WCSession.isSupported() else { return }
        session.delegate = self
        session.activate()
    }

    func sendHRSample(bpm: Int, timestamp: Date) {
        let message = WatchMessage.encodeHRSample(bpm: bpm, timestamp: timestamp)
        guard WCSession.isSupported() else { return }
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil) { error in
                #if DEBUG
                print("WatchConnectivity sendMessage failed: \(error.localizedDescription)")
                #endif
            }
        } else {
            session.transferUserInfo(message)
        }
    }

    private func handleIncoming(_ message: [String: Any]) {
        if WatchMessage.isSessionStart(message) {
            isSessionActive = true
            hrWorkoutManager?.start()
        } else if WatchMessage.isSessionEnd(message) {
            isSessionActive = false
            hrWorkoutManager?.stop()
        }
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {}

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
