import XCTest

@testable import SyncoUI

final class BlobSizeOptionTests: XCTestCase {
    func testEveryLimitReadsAsARoundNumber() {
        for option in BlobSizeOption.allCases {
            XCTAssertNil(option.title.rangeOfCharacter(from: CharacterSet(charactersIn: ".,٫")), option.title)
        }
    }

    func testTheNearestLimitIsChosen() {
        XCTAssertEqual(BlobSizeOption.nearest(0), .tenMegabytes)
        XCTAssertEqual(BlobSizeOption.nearest(1_000_000_000), .oneGigabyte)
        XCTAssertEqual(BlobSizeOption.nearest(.max), .unlimited)
    }
}
