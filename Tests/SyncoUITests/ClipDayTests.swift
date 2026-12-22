import Foundation
import XCTest

@testable import SyncoSync
@testable import SyncoUI

final class ClipDayTests: XCTestCase {
    private let calendar = Calendar.current

    func testClipsAreGroupedByDayNewestFirst() throws {
        let today = calendar.startOfDay(for: Date())
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        let older = try XCTUnwrap(calendar.date(byAdding: .day, value: -5, to: today))
        let days = ClipDay.grouping([
            clip("yesterday", at: yesterday.addingTimeInterval(60)),
            clip("first today", at: today.addingTimeInterval(1)),
            clip("older", at: older.addingTimeInterval(60)),
            clip("second today", at: today.addingTimeInterval(2)),
        ])

        XCTAssertEqual(days.map(\.day), [today, yesterday, older])
        XCTAssertEqual(days[0].clips.map(\.text), ["second today", "first today"])
        XCTAssertEqual(days[0].title, "Today")
        XCTAssertEqual(days[1].title, "Yesterday")
        XCTAssertFalse(["Today", "Yesterday"].contains(days[2].title))
    }

    func testNoClipsMakeNoDays() {
        XCTAssertTrue(ClipDay.grouping([]).isEmpty)
    }

    func testAClipIsShownOnOneLine() {
        XCTAssertEqual(clip("  first\n\n  second  \n", at: Date()).singleLine, "first second")
    }

    func testLongMenuTextIsShortened() {
        let long = String(repeating: "word ", count: 40)
        let shortened = MenuText.shortened(long)
        XCTAssertLessThanOrEqual(shortened.count, MenuText.maxCharacters)
        XCTAssertTrue(shortened.hasSuffix("…"))
        XCTAssertEqual(MenuText.shortened("short"), "short")
    }

    private func clip(_ text: String, at date: Date) -> ClipHistoryEntry {
        ClipHistoryEntry(text: text, isURL: false, at: date, fromPeer: false)
    }
}
