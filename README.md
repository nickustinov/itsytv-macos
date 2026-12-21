# Itsytv for Mac

[![Release](https://img.shields.io/github/v/release/nickustinov/itsytv-macos)](https://github.com/nickustinov/itsytv-macos/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/nickustinov/itsytv-macos/total)](https://github.com/nickustinov/itsytv-macos/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Swift 5.10](https://img.shields.io/badge/swift-5.10-orange.svg)](https://swift.org)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-brightgreen.svg)](https://www.apple.com/macos/sonoma/)
[![Homebrew](https://img.shields.io/badge/homebrew-cask-yellow.svg)](https://formulae.brew.sh/cask/itsytv)

Control your Apple TV from the Mac menu bar. Type a search with your keyboard, launch an app or pause a show without leaving the app you're working in.

**[Download the latest DMG](https://github.com/nickustinov/itsytv-macos/releases/latest)** · [What's new](CHANGELOG.md) · [Website](https://itsytv.app)

<p>
  <a href="docs/images/remote.png"><img src="docs/images/remote.png" width="49%" alt="Itsytv menu bar remote with playback controls and a directional pad" /></a>
  <a href="docs/images/nearest-tv.png"><img src="docs/images/nearest-tv.png" width="49%" alt="An arrow marks Office TV as the nearest Apple TV in the device list" /></a>
</p>

## Install and pair

The Mac app is free and open source. Open the DMG and drag Itsytv to Applications, or install it with Homebrew.

```bash
brew install --cask itsytv
```

You need macOS 14 Sonoma or later on Apple silicon or Intel, and an Apple TV HD or Apple TV 4K running tvOS 15 or later.

1. Connect your Mac and Apple TV to the same Wi-Fi network.
2. Open Itsytv, allow local network access and choose your Apple TV from the menu bar.
3. Enter the four-digit PIN shown on the TV. Itsytv saves the pairing in Keychain.

## Which TV opens?

**New in 2.0.** Take your Mac from the living room to the office and click the menu bar icon. If you've paired both TVs, Itsytv can open the one in the office. An arrow in the menu marks the nearest TV.

With two or more paired TVs on the network, macOS asks for Bluetooth access when you open the remote. Itsytv listens for signals from nearby Apple TVs. The remote still runs over Wi-Fi. If you decline or the signals are too close to call, Itsytv opens the last TV you used.

You can always choose a TV from the menu, give each TV a global hotkey or use the **Open itsytv remote** action in Shortcuts. Each TV remembers its own panel position.

## Keyboard controls

| Key | Action |
|---|---|
| Arrow keys | Move around |
| Return | Select |
| Escape | Go back |
| Delete | TV / Home |
| Space | Play or pause |
| ⌘K | Type in an Apple TV text field |
| ⌘F | Search installed apps |

Open **Keyboard shortcuts** to try or change the keys. In the **Apps** tab, drag apps into your preferred order.

## AppleScript and Shortcuts

Run these examples individually in Terminal. In Shortcuts, use **Run AppleScript** with the `tell application` line inside the quotes.

```bash
osascript -e 'tell application "Itsytv" to pause'
osascript -e 'tell application "Itsytv" to play'
osascript -e 'tell application "Itsytv" to open remote "Office TV"'
```

**New in 2.0.** With the TV connected, list the profiles and substitute a name from the result for `Alex`. To send a video, copy its link first.

```bash
osascript -e 'tell application "Itsytv" to list profiles'
osascript -e 'tell application "Itsytv" to switch profile "Alex"'
osascript -e 'tell application "Itsytv" to open link (the clipboard as text)'
```

The app on the TV decides which links it accepts. See the [full scripting dictionary](itsytv/itsytv.sdef) for commands to launch apps, press buttons, read playback status and more.

## Also on iPhone and iPad

The [App Store edition](https://apps.apple.com/app/itsytv/id6759216148) is a one-time purchase covering iPhone, iPad and Mac. On iPhone and iPad you can put the controls on either side and look up the cast, plot and rating of a show when the app shares what's playing.

For HomeKit lights, scenes and cameras in your Mac menu bar, see [Itsyhome](https://itsyhome.app).

## Troubleshooting

### Apple TV doesn't show a PIN code when pairing

If you send a pairing request but no PIN appears on your TV screen, your Apple TV is likely restricting which devices can connect to it. To fix this:

1. Open **Settings > AirPlay and Apple Home** on your Apple TV
2. Set **Allow access** to **Anyone on the same network**
3. Set **Require Password** to **Off** (after pairing is completed, Require Password can be turned back on)
4. Go to **Settings > General > Restrictions**
5. Set both **AirPlay Settings** and **Remote App Pairing** to **Allow**

The settings in step 2 and 5 need to stay on this value for itsytv to maintain a connection to your Apple TV.

### Remote disappears after a few seconds

If the remote panel closes on its own shortly after connecting, your Apple TV's AirPlay access setting is likely set to **Only people sharing this home**. Open **Settings** on your Apple TV, go to **AirPlay and Apple Home**, and change **Allow access** to **Anyone on the same network**.

### Nothing happens when I launch the app

Look for a small remote icon at the top right of your screen. On a MacBook with a notch, macOS can hide the icon when the menu bar is crowded.

Hold **⌘** and drag an unused icon off the menu bar. Once Itsytv appears, hold **⌘** and drag it to the right so it stays visible.

## FAQ

**Is it free?**
On the Mac, yes – free via Homebrew or the DMG, MIT-licensed open source. The [Mac App Store version](https://apps.apple.com/app/itsytv/id6759216148) is a one-time $4.99 universal purchase that also covers iPhone and iPad. No subscription, ads, or in-app purchases anywhere.

**Which Apple TVs work?**
Apple TV 4th generation or later running tvOS 15+, on the same local network as the Mac. Older Apple TVs don't support the protocol.

**Do I need the physical Siri Remote to pair?**
No. The Apple TV shows a four-digit PIN on the TV screen and you type it into Itsytv. Credentials are stored in the macOS Keychain and the connection is end-to-end encrypted.

**Why is the title missing or wrong?**
Itsytv displays the title, artwork and playback progress the streaming app shares with Apple TV. Netflix no longer reports what's playing. Apple TV sometimes reports the wrong title, even when playback controls work.

**Can it change the TV volume?**
Yes, when the Apple TV controls volume over HDMI-CEC (Settings → Remotes and Devices → Volume Control on the Apple TV). Learned infrared volume codes only work from the physical remote, since Macs have no IR blaster.

More guides: [control Apple TV from your Mac](https://itsytv.app/en/guides/control-apple-tv-from-mac) · [Apple TV pairing troubleshooting](https://itsytv.app/en/apple-tv-pairing) · [all Apple TV remote guides](https://itsytv.app/en/guides)

## Architecture

This app is a thin macOS UI layer on top of [itsytv-core](https://github.com/nickustinov/itsytv-core) – a Swift package that implements the Apple TV Companion Link and AirPlay protocols. The same core powers both the macOS and iOS apps.

```
itsytv-macos/itsytv/
├── itsytvApp.swift              # App entry point
├── UI/
│   ├── AppController.swift      # NSStatusItem, menu, floating panel, keyboard monitor
│   ├── MenuBarView.swift        # SwiftUI views: remote, now playing, app grid
│   ├── RemoteShortcuts.swift    # Shortcut hints on the remote, key → Apple TV button
│   ├── ShortcutsWindow.swift    # Keyboard shortcuts window: try and change every key
│   └── AppIconLoader.swift      # App icons from iTunes Lookup API
├── Shortcuts/
│   ├── RemoteShortcut.swift     # The remote's shortcut table and custom keys
│   └── ShortcutKeys.swift       # A key with modifiers, and how it's drawn
├── DesignSystem/
│   ├── DesignSystem.swift       # Colours, typography, spacing, sizing tokens
│   └── HighlightingMenuItemView.swift
├── AppIntents/
│   └── OpenRemoteIntent.swift   # Shortcuts action to open the remote for a specific Apple TV
├── Remote/
│   └── OpenNearest.swift        # When to listen and which paired TV to open
├── MRP/
│   └── Proto/                   # Protobuf definitions (.proto files)
└── Utilities/
    ├── ScriptCommands.swift     # AppleScript command handlers
    ├── UpdateChecker.swift      # Sparkle updates for direct downloads
    └── HotkeyManager.swift      # Global hotkey registration
```

All protocol, crypto, discovery, and device management code lives in [itsytv-core](https://github.com/nickustinov/itsytv-core).

## Build from source

Use Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). Clone both repositories into the same parent folder. The Mac project loads the Swift package at `../itsytv-core`.

```bash
brew install xcodegen
git clone https://github.com/nickustinov/itsytv-core.git
git clone https://github.com/nickustinov/itsytv-macos.git
cd itsytv-macos
xcodegen generate
open itsytv.xcodeproj
```

Select the **itsytv** scheme to run the direct build. Regenerate the project after changing `project.yml`. To run the Mac and Core tests from the Mac repository, use the following commands.

```bash
xcodebuild test -scheme itsytv -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO
(cd ../itsytv-core && swift test)
```

## Releasing

Maintainers need the Developer ID certificate and provisioning profile, a Keychain profile for notarization and the Sparkle signing key. Update `MARKETING_VERSION`, `CURRENT_PROJECT_VERSION` and [the changelog](CHANGELOG.md). From 2.0 onward the Mac build number uses a two-digit minor version and a two-digit upload counter. The first 2.0.0 build is `200001`.

Build and notarize the direct download. Set `version` to the release being built.

```bash
version=2.0.0
file="dist/Itsytv-$version.dmg"
bash scripts/build-release.sh
xcrun notarytool submit "$file" --keychain-profile itsytv-notary --wait
```

After Apple accepts the submission, staple and validate the ticket. Stapling changes the file, so sign the final DMG for Sparkle and calculate its checksum last.

```bash
xcrun stapler staple "$file"
xcrun stapler validate "$file"
spctl -a -vvv -t open --context context:primary-signature "$file"
sign_update --account itsytv "$file"
shasum -a 256 "$file"
```

Publish the DMG on GitHub with a tag pointing to the release commit. Verify the download before adding its URL, byte length, signature and release notes to the [Sparkle feed](https://itsytv.app/appcast.xml). The official [Homebrew cask](https://formulae.brew.sh/cask/itsytv) tracks GitHub releases automatically.

## License

MIT License (c) 2026 Nick Ustinov – see [LICENSE](LICENSE) for details.

## Author

**Nick Ustinov** – [@nickustinov](https://github.com/nickustinov)

## Acknowledgements

Protocol implementation informed by [pyatv](https://github.com/postlund/pyatv), the comprehensive Python library for Apple TV control.
