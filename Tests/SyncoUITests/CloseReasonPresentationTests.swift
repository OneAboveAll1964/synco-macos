import SyncoCore
import XCTest
@testable import SyncoUI

final class CloseReasonPresentationTests: XCTestCase {
    func testNoReasonShowsItsRawCode() {
        for reason in CloseReason.allKnown {
            XCTAssertFalse(reason.explanation.localizedCaseInsensitiveContains(reason.rawValue), reason.rawValue)
            XCTAssertTrue(reason.explanation.hasSuffix("."), reason.rawValue)
        }
    }

    func testAnUnknownReasonStillReadsAsASentence() {
        XCTAssertEqual(CloseReason(rawValue: "somethingNew").explanation, "The connection was closed.")
    }
}
