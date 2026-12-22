import Foundation
import SyncoSync

struct ClipDay: Identifiable, Hashable {
    let day: Date
    let clips: [ClipHistoryEntry]

    var id: Date { day }

    var title: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(date: .complete, time: .omitted)
    }

    static func grouping(_ clips: [ClipHistoryEntry]) -> [ClipDay] {
        let calendar = Calendar.current
        return Dictionary(grouping: clips) { calendar.startOfDay(for: $0.at) }
            .map { ClipDay(day: $0.key, clips: $0.value.sorted { $0.at > $1.at }) }
            .sorted { $0.day > $1.day }
    }
}
