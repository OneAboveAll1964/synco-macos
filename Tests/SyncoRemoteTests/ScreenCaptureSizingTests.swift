import XCTest
@testable import SyncoRemote

final class ScreenCaptureSizingTests: XCTestCase {

    func testARetinaDisplayStreamsAtNativePixelsWhenThePhoneAllowsIt() {
        let size = ScreenCapture.fittedSize(
            nativeWidth: 3456,
            nativeHeight: 2234,
            maxWidth: 2992,
            maxHeight: 2304
        )
        XCTAssertEqual(size.width, 2992)
        XCTAssertEqual(size.height, 1934)
    }

    func testTheStreamNeverExceedsTheDisplayItCameFrom() {
        let size = ScreenCapture.fittedSize(
            nativeWidth: 1920,
            nativeHeight: 1080,
            maxWidth: 4096,
            maxHeight: 4096
        )
        XCTAssertEqual(size.width, 1920)
        XCTAssertEqual(size.height, 1080)
    }

    func testTheTighterBoundWins() {
        let size = ScreenCapture.fittedSize(
            nativeWidth: 3456,
            nativeHeight: 2234,
            maxWidth: 2992,
            maxHeight: 1080
        )
        XCTAssertEqual(size.height, 1080)
        XCTAssertLessThanOrEqual(size.width, 2992)
    }

    func testDimensionsStayEvenForTheEncoder() {
        let size = ScreenCapture.fittedSize(
            nativeWidth: 1333,
            nativeHeight: 999,
            maxWidth: 777,
            maxHeight: 777
        )
        XCTAssertEqual(size.width % 2, 0)
        XCTAssertEqual(size.height % 2, 0)
    }

    func testAnUnreadableDisplayFallsBackInsteadOfCrashing() {
        let size = ScreenCapture.fittedSize(nativeWidth: 0, nativeHeight: 0, maxWidth: 1280, maxHeight: 1280)
        XCTAssertEqual(size.width, 2)
        XCTAssertEqual(size.height, 2)
    }

    func testBitrateScalesWithPixelsAndStaysInBounds() {
        let small = H264Encoder.suggestedBitrate(width: 640, height: 360, fps: 60)
        let medium = H264Encoder.suggestedBitrate(width: 2992, height: 1934, fps: 60)
        let huge = H264Encoder.suggestedBitrate(width: 7680, height: 4320, fps: 60)
        XCTAssertEqual(small, 8_000_000, "a tiny stream still gets the floor")
        XCTAssertGreaterThan(medium, small)
        XCTAssertEqual(huge, 60_000_000, "an enormous stream is capped")
    }
}
