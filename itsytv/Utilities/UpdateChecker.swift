#if !APPSTORE && canImport(Sparkle)
import AppKit
import Combine
import Sparkle

/// Wraps Sparkle's updater controller for the status bar menu and SwiftUI Settings.
final class UpdateChecker: NSObject, ObservableObject, SPUStandardUserDriverDelegate {
    static let shared = UpdateChecker()

    @Published private(set) var canCheckForUpdates = false

    var automaticallyChecksForUpdates: Bool {
        get { controller.updater.automaticallyChecksForUpdates }
        set {
            objectWillChange.send()
            controller.updater.automaticallyChecksForUpdates = newValue
        }
    }

    private var controller: SPUStandardUpdaterController!
    private var cancellable: AnyCancellable?

    private override init() {
        super.init()
        controller = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: self
        )
        cancellable = controller.updater
            .publisher(for: \.canCheckForUpdates)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.canCheckForUpdates = value
            }
    }

    static func check() {
        shared.checkForUpdates()
    }

    func checkForUpdates() {
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }

    // Bring scheduled update windows to the front in an LSUIElement menu bar app.
    func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool,
        forUpdate update: SUAppcastItem,
        state: SPUUserUpdateState
    ) {
        if handleShowingUpdate {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
#endif
