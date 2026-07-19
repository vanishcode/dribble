//
//  PhoneConnectivityManager.swift
//  dribble
//
//  接收 Apple Watch 同步过来的拍球训练记录并写入 SwiftData。
//

import Foundation
import SwiftData
import WatchConnectivity

final class PhoneConnectivityManager: NSObject {
    static let shared = PhoneConnectivityManager()

    private var container: ModelContainer?

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func configure(with container: ModelContainer) {
        self.container = container
    }

    private func save(userInfo: [String: Any]) {
        guard let container,
              let count = userInfo["count"] as? Int,
              let duration = userInfo["duration"] as? TimeInterval else { return }
        let id = (userInfo["id"] as? String).flatMap(UUID.init) ?? UUID()
        let date = userInfo["date"] as? Date ?? Date()

        Task { @MainActor in
            let ctx = container.mainContext
            let fd = FetchDescriptor<DribbleSession>(predicate: #Predicate { $0.id == id })
            guard (try? ctx.fetchCount(fd)) == 0 else { return }
            ctx.insert(DribbleSession(id: id, date: date, count: count, duration: duration))
            try? ctx.save()
        }
    }
}

extension PhoneConnectivityManager: WCSessionDelegate {
    func session(_: WCSession, activationDidCompleteWith _: WCSessionActivationState, error _: Error?) {}
    func sessionDidBecomeInactive(_: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    func session(_: WCSession, didReceiveUserInfo userInfo: [String: Any]) { save(userInfo: userInfo) }
}
