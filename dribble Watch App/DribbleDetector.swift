//
//  DribbleDetector.swift
//  dribble Watch App
//
//  用 CoreMotion 设备运动数据检测拍球动作并计数。
//

import Combine
import CoreMotion
import WatchKit

final class DribbleDetector: ObservableObject {
    @Published private(set) var count = 0
    @Published private(set) var isRunning = false

    private let motionManager = CMMotionManager()
    private var startDate: Date?
    private var lastPeakDate: Date?

    private var magnitudeWindow: [Double] = []
    private let windowSize = 50

    private let refractoryInterval: TimeInterval = 0.3
    private let thresholdFactor = 2.5
    private let thresholdFloor = 1.0

    @discardableResult
    func start() -> Bool {
        count = 0
        magnitudeWindow.removeAll()
        lastPeakDate = nil
        startDate = Date()

        guard motionManager.isDeviceMotionAvailable else {
            isRunning = false
            return false
        }
        motionManager.deviceMotionUpdateInterval = 1.0 / 50.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            self.process(magnitude: self.magnitude(of: motion.userAcceleration))
        }
        isRunning = true
        return true
    }

    @discardableResult
    func stop() -> (count: Int, duration: TimeInterval) {
        motionManager.stopDeviceMotionUpdates()
        isRunning = false
        let duration = startDate.map { Date().timeIntervalSince($0) } ?? 0
        return (count, duration)
    }

    func simulateDribble() { registerDribble() }

    private func magnitude(of a: CMAcceleration) -> Double {
        (a.x * a.x + a.y * a.y + a.z * a.z).squareRoot()
    }

    private func process(magnitude: Double) {
        magnitudeWindow.append(magnitude)
        if magnitudeWindow.count > windowSize { magnitudeWindow.removeFirst() }
        guard magnitudeWindow.count >= windowSize / 2 else { return }

        let mean = magnitudeWindow.reduce(0, +) / Double(magnitudeWindow.count)
        let variance = magnitudeWindow.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(magnitudeWindow.count)
        let threshold = max(mean + thresholdFactor * variance.squareRoot(), thresholdFloor)

        let now = Date()
        if magnitude > threshold, lastPeakDate.map({ now.timeIntervalSince($0) >= refractoryInterval }) ?? true {
            lastPeakDate = now
            registerDribble()
        }
    }

    private func registerDribble() {
        count += 1
        WKInterfaceDevice.current().play(.click)
    }
}
