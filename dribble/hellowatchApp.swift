//
//  dribbleApp.swift
//  dribble
//
//  Created by WANG JINGHAO on 2026/07/19.
//

import SwiftUI
import SwiftData

@main
struct dribbleApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: DribbleSession.self)
        } catch {
            fatalError("无法初始化 SwiftData 容器: \(error)")
        }
        PhoneConnectivityManager.shared.configure(with: container)
    }

    var body: some Scene {
        WindowGroup { ContentView() }
            .modelContainer(container)
    }
}
