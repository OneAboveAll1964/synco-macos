import Foundation
import SyncoCore
import SyncoSettings
import SyncoSync
import XCTest

@testable import SyncoUI

final class PairedDeviceTests: XCTestCase {
    private let publicKey = Data((0..<32).map { UInt8($0) })
    private let deviceID = DeviceID("mmg42klgyqzwneis")!

    func testTheSummarySaysWhatMovesInEachDirection() {
        let textOnly = ClipTypeFlags(text: true, image: false, file: false)
        let expected: [(PeerDirectionPolicy, String)] = [
            (.bidirectional, "Both ways · Text, Images, Files"),
            (.sendOnly, "Send only · Text, Images, Files"),
            (.receiveOnly, "Receive only · Text, Images, Files"),
            (.disabled, "Nothing is copied"),
            (PeerDirectionPolicy(send: textOnly, receive: textOnly), "Both ways · Text"),
            (PeerDirectionPolicy(send: textOnly, receive: .none), "Send only · Text"),
            (
                PeerDirectionPolicy(send: textOnly, receive: .all),
                "Sends Text · Receives Text, Images, Files"
            ),
        ]
        for (policy, summary) in expected {
            XCTAssertEqual(device(policy: policy).summary, summary)
        }
    }

    func testADeviceWithoutASnapshotIsOffline() {
        let device = device(policy: .bidirectional)
        XCTAssertEqual(device.name, "Phone")
        XCTAssertEqual(device.status, .idle)
        XCTAssertTrue(device.isUsable)
    }

    func testARejectedKeyAsksToPairAgain() {
        let device = device(policy: .bidirectional, rejected: true)
        XCTAssertFalse(device.isUsable)
        XCTAssertTrue(device.summary.contains("pair again"))
    }

    private func device(policy: PeerDirectionPolicy, rejected: Bool = false) -> PairedDevice {
        PairedDevice(
            record: TrustedPeerRecord(
                deviceID: deviceID,
                staticPublicKey: publicKey,
                displayName: "Phone",
                platform: .android,
                rejected: rejected
            ),
            peer: nil,
            policy: policy
        )
    }
}
