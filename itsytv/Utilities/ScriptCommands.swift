import AppKit
import os.log
import ItsytvCore

private let log = Logger(subsystem: "com.itsytv.app", category: "Script")

@MainActor
private func ensureConnected(_ manager: AppleTVManager) {
    if manager.connectionStatus == .disconnected {
        manager.connectToLastConnectedDevice()
    }
}

private func companionButton(named raw: String) -> CompanionButton? {
    switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "up": return .up
    case "down": return .down
    case "left": return .left
    case "right": return .right
    case "select", "ok", "enter": return .select
    case "menu", "back": return .menu
    case "home", "tv": return .home
    case "volumeup", "volume_up", "volume-up", "volup": return .volumeUp
    case "volumedown", "volume_down", "volume-down", "voldown": return .volumeDown
    case "siri": return .siri
    case "screensaver": return .screensaver
    case "sleep": return .sleep
    case "wake": return .wake
    case "playpause", "play_pause", "play-pause", "toggle": return .playPause
    case "channelup", "channel_up", "channel-up": return .channelUp
    case "channeldown", "channel_down", "channel-down": return .channelDown
    case "guide": return .guide
    case "pageup", "page_up", "page-up": return .pageUp
    case "pagedown", "page_down", "page-down": return .pageDown
    default: return nil
    }
}

private func connectionStatusString(_ status: ConnectionStatus) -> String {
    switch status {
    case .disconnected: return "disconnected"
    case .connecting: return "connecting"
    case .pairing: return "pairing"
    case .connected: return "connected"
    case .localNetworkDenied: return "localNetworkDenied"
    case .error(let message): return "error: \(message)"
    }
}

private func encodeJSON<T: Encodable>(_ value: T) -> String {
    let encoder = JSONEncoder()
    guard let data = try? encoder.encode(value),
          let text = String(data: data, encoding: .utf8) else {
        return "{}"
    }
    return text
}

// Permissive on unknown state: only skip when we *know* the TV is already
// in the requested state. nowPlaying = nil (no MRP update yet on this
// session) means we forward the command – MRP .pause / .play is a safe
// no-op TV-side when nothing is loaded.

@objc(ITSPauseScriptCommand)
final class PauseScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else {
                log.error("pause: AppDelegate.shared not available")
                return
            }
            ensureConnected(manager)
            if let np = manager.mrpManager.nowPlaying, !np.isPlaying { return }
            manager.mrpManager.sendCommand(.pause)
        }
        return nil
    }
}

@objc(ITSPlayScriptCommand)
final class PlayScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else {
                log.error("play: AppDelegate.shared not available")
                return
            }
            ensureConnected(manager)
            if let np = manager.mrpManager.nowPlaying, np.isPlaying { return }
            manager.mrpManager.sendCommand(.play)
        }
        return nil
    }
}

@objc(ITSTogglePlayPauseScriptCommand)
final class TogglePlayPauseScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else {
                log.error("toggle play pause: AppDelegate.shared not available")
                return
            }
            ensureConnected(manager)
            if manager.mrpManager.isConnected {
                manager.mrpManager.sendCommand(.togglePlayPause)
            } else {
                manager.pressButton(.playPause)
            }
        }
        return nil
    }
}

@objc(ITSSkipForwardScriptCommand)
final class SkipForwardScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        let seconds = (evaluatedArguments?["seconds"] as? NSNumber)?.floatValue ?? 15
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.mrpManager.sendSkip(.skipForward, interval: max(1, seconds))
        }
        return nil
    }
}

@objc(ITSSkipBackwardScriptCommand)
final class SkipBackwardScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        let seconds = (evaluatedArguments?["seconds"] as? NSNumber)?.floatValue ?? 15
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.mrpManager.sendSkip(.skipBackward, interval: max(1, seconds))
        }
        return nil
    }
}

@objc(ITSNextTrackScriptCommand)
final class NextTrackScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.mrpManager.sendCommand(.nextTrack)
        }
        return nil
    }
}

@objc(ITSPreviousTrackScriptCommand)
final class PreviousTrackScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.mrpManager.sendCommand(.previousTrack)
        }
        return nil
    }
}

@objc(ITSToggleMuteScriptCommand)
final class ToggleMuteScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.toggleMute()
        }
        return nil
    }
}

@objc(ITSVolumeUpScriptCommand)
final class VolumeUpScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.volumeUp)
        }
        return nil
    }
}

@objc(ITSVolumeDownScriptCommand)
final class VolumeDownScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.volumeDown)
        }
        return nil
    }
}

@objc(ITSGoHomeScriptCommand)
final class GoHomeScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.home)
        }
        return nil
    }
}

@objc(ITSGoBackScriptCommand)
final class GoBackScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.menu)
        }
        return nil
    }
}

@objc(ITSSleepTVScriptCommand)
final class SleepTVScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.sleep)
        }
        return nil
    }
}

@objc(ITSWakeTVScriptCommand)
final class WakeTVScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(.wake)
        }
        return nil
    }
}

@objc(ITSPressButtonScriptCommand)
final class PressButtonScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        guard let name = directParameter as? String,
              let button = companionButton(named: name) else {
            scriptErrorNumber = errAEParamMissed
            scriptErrorString = "Unknown button name"
            return nil
        }
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.pressButton(button)
        }
        return nil
    }
}

@objc(ITSLaunchAppScriptCommand)
final class LaunchAppScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        guard let query = (directParameter as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !query.isEmpty else {
            scriptErrorNumber = errAEParamMissed
            scriptErrorString = "Missing app bundle ID or name"
            return nil
        }
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            let lowered = query.lowercased()
            let bundleID = manager.orderedApps.first(where: {
                $0.bundleID.lowercased() == lowered || $0.name.lowercased() == lowered
            })?.bundleID ?? query
            manager.launchApp(bundleID: bundleID)
        }
        return nil
    }
}

@objc(ITSOpenLinkScriptCommand)
final class OpenLinkScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        guard let text = (directParameter as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              let link = URL(string: text), link.scheme != nil else {
            scriptErrorNumber = errAEParamMissed
            scriptErrorString = "Missing link"
            return nil
        }
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            ensureConnected(manager)
            manager.openLink(link)
        }
        return nil
    }
}

@objc(ITSOpenRemoteScriptCommand)
final class OpenRemoteScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        let query = (directParameter as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        Task { @MainActor in
            guard let appDelegate = AppDelegate.shared else { return }
            let manager = appDelegate.manager
            let targetID: String?
            if let query, !query.isEmpty {
                let lowered = query.lowercased()
                targetID = manager.discoveredDevices.first(where: {
                    $0.id.lowercased() == lowered || $0.name.lowercased() == lowered
                })?.id ?? query
            } else {
                targetID = manager.lastConnectedDeviceID
            }
            appDelegate.appController?.openRemote(for: targetID)
        }
        return nil
    }
}

@objc(ITSConnectTVScriptCommand)
final class ConnectTVScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        let query = (directParameter as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        Task { @MainActor in
            guard let manager = AppDelegate.shared?.manager else { return }
            if let query, !query.isEmpty {
                let lowered = query.lowercased()
                if let device = manager.discoveredDevices.first(where: {
                    $0.id.lowercased() == lowered || $0.name.lowercased() == lowered
                }) {
                    manager.connect(to: device)
                    return
                }
            }
            manager.connectToLastConnectedDevice()
        }
        return nil
    }
}

// MARK: - JSON query commands

private struct ScriptNowPlayingPayload: Encodable {
    let title: String?
    let artist: String?
    let album: String?
    let isPlaying: Bool
    let duration: Double?
    let position: Double
    let appBundleID: String?
}

private struct ScriptStatusPayload: Encodable {
    let connected: Bool
    let status: String
    let deviceName: String?
    let deviceID: String?
    let nowPlaying: ScriptNowPlayingPayload?
}

private struct ScriptAppPayload: Encodable {
    let bundleID: String
    let name: String
}

private struct ScriptDevicePayload: Encodable {
    let id: String
    let name: String
    let connected: Bool
    let paired: Bool
}

@objc(ITSGetStatusScriptCommand)
final class GetStatusScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            guard let manager = AppDelegate.shared?.manager else {
                return encodeJSON(ScriptStatusPayload(
                    connected: false,
                    status: "unavailable",
                    deviceName: nil,
                    deviceID: nil,
                    nowPlaying: nil
                ))
            }
            let np = manager.mrpManager.nowPlaying.map { state in
                ScriptNowPlayingPayload(
                    title: state.title,
                    artist: state.artist,
                    album: state.album,
                    isPlaying: state.isPlaying,
                    duration: state.duration,
                    position: state.currentPosition,
                    appBundleID: manager.mrpManager.activeAppBundleID
                )
            }
            return encodeJSON(ScriptStatusPayload(
                connected: manager.connectionStatus == .connected,
                status: connectionStatusString(manager.connectionStatus),
                deviceName: manager.connectedDeviceName,
                deviceID: manager.connectedDeviceID,
                nowPlaying: np
            ))
        }
    }
}

@objc(ITSListAppsScriptCommand)
final class ListAppsScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            guard let manager = AppDelegate.shared?.manager else { return "[]" }
            let apps = manager.orderedApps.map { ScriptAppPayload(bundleID: $0.bundleID, name: $0.name) }
            return encodeJSON(apps)
        }
    }
}

@objc(ITSListProfilesScriptCommand)
final class ListProfilesScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            encodeJSON((AppDelegate.shared?.manager.profiles ?? []).map(\.name))
        }
    }
}

@objc(ITSSwitchProfileScriptCommand)
final class SwitchProfileScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            let name = (directParameter as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard let manager = AppDelegate.shared?.manager,
                  let profile = manager.profiles.first(where: { $0.name.lowercased() == name }) else {
                scriptErrorNumber = errAEParamMissed
                scriptErrorString = "No such profile on the connected Apple TV"
                return nil
            }
            manager.switchProfile(to: profile)
            return nil
        }
    }
}

@objc(ITSListDevicesScriptCommand)
final class ListDevicesScriptCommand: NSScriptCommand {
    override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            guard let manager = AppDelegate.shared?.manager else { return "[]" }
            let devices = manager.discoveredDevices.map { device in
                ScriptDevicePayload(
                    id: device.id,
                    name: device.name,
                    connected: manager.connectedDeviceID == device.id && manager.connectionStatus == .connected,
                    paired: KeychainStorage.load(for: device.id) != nil
                )
            }
            return encodeJSON(devices)
        }
    }
}
