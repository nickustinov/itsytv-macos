import XCTest

final class OpenNearestTests: XCTestCase {

    // MARK: - Which Apple TV opens

    func testTheNearestAppleTVOpens() {
        XCTAssertEqual(OpenNearest.deviceToOpen(nearest: "Office TV", last: "Kitchen TV") { _ in true }, "Office TV")
    }

    func testWithoutAClearNearestTheLastAppleTVOpens() {
        XCTAssertEqual(OpenNearest.deviceToOpen(nearest: nil, last: "Kitchen TV") { _ in true }, "Kitchen TV")
    }

    func testANearestAppleTVThatIsNotPairedDoesNotOpen() {
        XCTAssertEqual(OpenNearest.deviceToOpen(nearest: "Office TV", last: "Kitchen TV") { $0 != "Office TV" }, "Kitchen TV")
    }

    // MARK: - When Itsytv listens

    private func listens(
        pairedCount: Int = 2,
        disconnected: Bool = true,
        asksForAccess: Bool = false,
        isOpening: Bool = false
    ) -> Bool {
        OpenNearest.listens(
            pairedCount: pairedCount, disconnected: disconnected, asksForAccess: asksForAccess, isOpening: isOpening)
    }

    func testItListensFromTwoPairedAppleTVs() {
        XCTAssertFalse(listens(pairedCount: 0))
        XCTAssertFalse(listens(pairedCount: 1))
        XCTAssertTrue(listens(pairedCount: 2))
    }

    func testItDoesNotListenWhileARemoteIsConnected() {
        XCTAssertFalse(listens(disconnected: false))
    }

    // MARK: - When macOS asks for Bluetooth access

    /// Not at login or in the background, where nobody would know what it's for.
    func testItDoesNotAskOutOfTheBlue() {
        XCTAssertFalse(listens(asksForAccess: true))
    }

    func testItAsksWhenTheUserOpensTheRemote() {
        XCTAssertTrue(listens(asksForAccess: true, isOpening: true))
    }

    func testItNeverAsksWithOnePairedAppleTV() {
        XCTAssertFalse(listens(pairedCount: 1, asksForAccess: true, isOpening: true))
    }
}
