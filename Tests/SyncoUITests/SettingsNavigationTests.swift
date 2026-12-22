import SyncoCore
import XCTest

@testable import SyncoUI

@MainActor
final class SettingsNavigationTests: XCTestCase {
    private let device = DeviceID("abcdefghij234567")!

    func testEveryPaneIsInTheSidebarOnce() {
        let listed = SettingsPane.sidebarGroups.flatMap(\.self)
        XCTAssertEqual(listed.count, SettingsPane.allCases.count)
        XCTAssertEqual(Set(listed), Set(SettingsPane.allCases))
    }

    func testBackAndForwardRetraceThePanes() {
        let navigation = SettingsNavigation()
        navigation.show(.clips)
        navigation.show(.about)

        navigation.goBack()
        XCTAssertEqual(navigation.place.pane, .clips)
        navigation.goBack()
        XCTAssertEqual(navigation.place.pane, .general)
        XCTAssertFalse(navigation.canGoBack)

        navigation.goForward()
        navigation.goForward()
        XCTAssertEqual(navigation.place.pane, .about)
        XCTAssertFalse(navigation.canGoForward)
    }

    func testGoingSomewhereNewDropsTheForwardPlaces() {
        let navigation = SettingsNavigation()
        navigation.show(.clips)
        navigation.goBack()
        navigation.show(.transfers)
        XCTAssertFalse(navigation.canGoForward)
    }

    func testBackFromADeviceLandsOnTheDeviceList() {
        let navigation = SettingsNavigation()
        navigation.show(device)
        XCTAssertEqual(navigation.devicePath, [device])

        navigation.goBack()
        XCTAssertEqual(navigation.place.pane, .devices)
        XCTAssertEqual(navigation.devicePath, [])
    }

    func testLeavingDevicesForgetsWhichDeviceWasOpen() {
        let navigation = SettingsNavigation()
        navigation.show(device)
        navigation.selection = .clips
        navigation.devicePath = [device]
        XCTAssertEqual(navigation.place, SettingsNavigation.Place(pane: .clips))

        navigation.selection = .devices
        XCTAssertEqual(navigation.devicePath, [])
    }

    func testClosingTheWindowClearsTheHistoryButKeepsThePane() {
        let navigation = SettingsNavigation()
        navigation.show(.clips)
        navigation.show(.about)
        navigation.goBack()
        navigation.clearHistory()
        XCTAssertFalse(navigation.canGoBack)
        XCTAssertFalse(navigation.canGoForward)
        XCTAssertEqual(navigation.place.pane, .clips)
    }
}
