//
//  DribbleSession.swift
//  dribble
//
//  一次拍球训练的持久化记录(SwiftData)。
//

import Foundation
import SwiftData

@Model
final class DribbleSession {
    @Attribute(.unique) var id: UUID
    var date: Date
    var count: Int
    var duration: TimeInterval

    init(id: UUID = UUID(), date: Date, count: Int, duration: TimeInterval) {
        self.id = id
        self.date = date
        self.count = count
        self.duration = duration
    }
}
