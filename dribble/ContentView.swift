//
//  ContentView.swift
//  dribble
//
//  Created by WANG JINGHAO on 2026/07/19.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DribbleSession.date, order: .reverse)
    private var sessions: [DribbleSession]

    /// 按天分组，每天下面保留每一次独立的训练记录。
    private var groupedByDay: [(day: Date, sessions: [DribbleSession])] {
        let cal = Calendar.current
        return Dictionary(grouping: sessions) { cal.startOfDay(for: $0.date) }
            .map { (day: $0, sessions: $1.sorted { $0.date > $1.date }) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty { emptyState } else { sessionList }
            }
            .navigationTitle("拍球记录")
            .toolbar {
                if !sessions.isEmpty {
                    ToolbarItem(placement: .destructiveAction) {
                        Button("清空", role: .destructive, action: clearAllRecords)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView("还没有记录", systemImage: "basketball.fill",
            description: Text("在 Apple Watch 上开始一次拍球训练,结束后会自动同步到这里"))
    }

    private var sessionList: some View {
        List {
            ForEach(groupedByDay, id: \.day) { group in
                Section(dayTitle(group.day)) {
                    ForEach(group.sessions) { session in
                        sessionRow(session)
                            .swipeActions(edge: .trailing) {
                                Button("删除", role: .destructive) {
                                    deleteSession(session)
                                }
                            }
                    }
                }
            }
        }
    }

    private func dayTitle(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "今天" }
        if cal.isDateInYesterday(date) { return "昨天" }
        return date.formatted(.dateTime.month(.abbreviated).day(.defaultDigits).weekday(.abbreviated))
    }

    private func sessionRow(_ s: DribbleSession) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(s.date, format: .dateTime.hour().minute())
                    .font(.headline)
                Text(fmtDur(s.duration))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(s.count)")
                .font(.title2.bold())
                .foregroundStyle(.orange)
            + Text(" 次")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func fmtDur(_ i: TimeInterval) -> String {
        let t = max(0, Int(i))
        return t >= 60 ? String(format: "%d分%02d秒", t/60, t%60) : "\(t)秒"
    }

    private func clearAllRecords() {
        for session in sessions {
            modelContext.delete(session)
        }
        try? modelContext.save()
    }

    private func deleteSession(_ session: DribbleSession) {
        modelContext.delete(session)
        try? modelContext.save()
    }
}

#Preview {
    ContentView().modelContainer(for: DribbleSession.self, inMemory: true)
}
