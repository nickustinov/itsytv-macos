/// Opening Itsytv connects to the paired Apple TV in the same room rather than the last one used.
/// Itsytv tells them apart by the strength of their Bluetooth signals.
enum OpenNearest {
    /// With one paired Apple TV there is nothing to choose, so Itsytv doesn't listen – and never asks
    /// for Bluetooth access. While a remote is connected there's no Apple TV to pick either.
    /// - Parameters:
    ///   - asksForAccess: Listening would make macOS ask for Bluetooth access.
    ///   - isOpening: The user is opening the remote: the moment to ask, not at login.
    static func listens(pairedCount: Int, disconnected: Bool, asksForAccess: Bool, isOpening: Bool) -> Bool {
        pairedCount > 1 && disconnected && (isOpening || !asksForAccess)
    }

    /// The last Apple TV opens whenever the nearest one isn't clear, or isn't paired.
    static func deviceToOpen(nearest: String?, last: String?, isPaired: (String) -> Bool) -> String? {
        guard let nearest, isPaired(nearest) else { return last }
        return nearest
    }
}
