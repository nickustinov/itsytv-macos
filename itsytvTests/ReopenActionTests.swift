import XCTest

final class ReopenActionTests: XCTestCase {
    func testOpenRemoteComesToTheFront() {
        XCTAssertEqual(ReopenAction.decide(remoteIsOpen: true, deviceToOpen: "tv-1"), .focusRemote)
    }

    func testPairedAppleTVNearbyOpensItsRemote() {
        XCTAssertEqual(ReopenAction.decide(remoteIsOpen: false, deviceToOpen: "tv-1"), .openRemote(deviceID: "tv-1"))
    }

    func testWithoutAPairedAppleTVTheDeviceMenuOpens() {
        XCTAssertEqual(ReopenAction.decide(remoteIsOpen: false, deviceToOpen: nil), .showDevices)
    }
}
