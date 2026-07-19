//
//  dribbleApp.swift
//  dribble Watch App
//
//  Created by WANG JINGHAO on 2026/07/19.
//

import SwiftUI

@main
struct dribble_Watch_AppApp: App {
    init() { _ = WatchConnectivityManager.shared }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
