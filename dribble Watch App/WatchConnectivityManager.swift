//
//  WatchConnectivityManager.swift
//  dribble Watch App
//
//  通过 WatchConnectivity 把训练结果可靠地同步到 iPhone。
//

import Combine
import WatchConnectivity

final class WatchConnectivityManager: NSObject, ObservableObject {
    static let shared = WatchConnectivityManager()

    @Published private(set) var lastSyncSucceeded: Bool?

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func sendSession(count: Int, duration: TimeInterval) {
        guard WCSession.isSupported() else { lastSyncSucceeded = false; return }
        WCSession.default.transferUserInfo([
            "id": UUID().uuidString,
            "count": count,
            "duration": duration,
            "date": Date()
        ])
        lastSyncSucceeded = true
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}
}
