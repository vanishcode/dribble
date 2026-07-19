//
//  ContentView.swift
//  dribble Watch App
//
//  Created by WANG JINGHAO on 2026/07/19.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var detector = DribbleDetector()
    @StateObject private var connectivity = WatchConnectivityManager.shared

    @State private var phase: Phase = .idle
    @State private var sessionStart = Date()
    @State private var result: (count: Int, duration: TimeInterval)?
    @State private var extendedSession = WKExtendedRuntimeSession()
    @State private var sensorUnavailable = false

    private enum Phase { case idle, running, finished }

    var body: some View {
        VStack(spacing: 8) {
            switch phase {
            case .idle:    idleView
            case .running: runningView
            case .finished: finishedView
            }
        }
        .padding()
    }

    private var idleView: some View {
        VStack(spacing: 12) {
            Image(systemName: "basketball.fill")
                .font(.system(size: 40)).foregroundStyle(.orange)
            Button("开始拍球") { startSession() }
                .buttonStyle(.borderedProminent).tint(.orange)
        }
    }

    private var runningView: some View {
        VStack(spacing: 6) {
            Text("\(detector.count)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(.orange).contentTransition(.numericText())

            TimelineView(.periodic(from: sessionStart, by: 1)) { ctx in
                Text(formatDuration(ctx.date.timeIntervalSince(sessionStart)))
                    .font(.footnote).foregroundStyle(.secondary).monospacedDigit()
            }

            if sensorUnavailable {
                Button("模拟拍球 +1") { detector.simulateDribble() }.font(.footnote)
            }

            Button("结束训练") { finishSession() }
                .buttonStyle(.borderedProminent).tint(.red)
        }
    }

    private var finishedView: some View {
        VStack(spacing: 4) {
            if let result {
                Text("本次拍球")
                    .font(.subheadline.weight(.semibold))
                Text("\(result.count) 次")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.orange)
                Text("用时 \(formatDuration(result.duration))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if connectivity.lastSyncSucceeded == true {
                    Label("已同步到 iPhone", systemImage: "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(.green)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }
            Button("再来一次") { phase = .idle }
                .buttonStyle(.borderedProminent).tint(.orange)
                .padding(.top, 2)
        }
    }

    private func startSession() {
        sessionStart = Date()
        extendedSession = WKExtendedRuntimeSession()
        extendedSession.start()
        sensorUnavailable = !detector.start()
        phase = .running
    }

    private func finishSession() {
        let r = detector.stop()
        extendedSession.invalidate()
        guard r.count > 0 else {
            phase = .idle
            return
        }
        result = r
        connectivity.sendSession(count: r.count, duration: r.duration)
        phase = .finished
    }

    private func formatDuration(_ i: TimeInterval) -> String {
        let t = max(0, Int(i))
        return String(format: "%d:%02d", t / 60, t % 60)
    }
}

#Preview { ContentView() }
