<p align="center">
  <img src="docs/readme-icon.png" width="160" height="160" alt="Synco icon">
</p>

<h1 align="center">Synco for macOS</h1>

<p align="center">
  <b>One clipboard for your Mac and your Android phone.</b><br>
  Copy text, rich text, links, images, files and whole folders on one and paste them on the other.<br>
  It lives in the menu bar and works over your own network, with no account, no server and no cloud.
</p>

<p align="center">
  <a href="https://github.com/OneAboveAll1964/synco-macos/releases/latest"><img src="https://img.shields.io/github/v/release/OneAboveAll1964/synco-macos?style=flat&color=007aff&label=release" alt="Latest release"></a>
  <a href="https://github.com/OneAboveAll1964/synco-macos/releases"><img src="https://img.shields.io/github/downloads/OneAboveAll1964/synco-macos/total?style=flat&color=007aff&label=downloads" alt="Downloads"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?style=flat&logo=apple&logoColor=white" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-f05138?style=flat&logo=swift&logoColor=white" alt="Swift, SwiftUI and AppKit">
  <img src="https://img.shields.io/badge/network-local%20only-2ea44f?style=flat" alt="Local network only">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT%20%2B%20attribution-blue?style=flat" alt="MIT License with attribution"></a>
</p>

<p align="center">
  <a href="https://github.com/OneAboveAll1964/synco-macos/releases/latest"><b>Download Synco</b></a>
  &nbsp;·&nbsp;
  <a href="#features">Features</a>
  &nbsp;·&nbsp;
  <a href="#install">Install</a>
  &nbsp;·&nbsp;
  <a href="#first-run">First run</a>
  &nbsp;·&nbsp;
  <a href="#build-from-source">Build</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/OneAboveAll1964/synco-android">Android app</a>
</p>

<p align="center">
  <img src="docs/screenshots/synced-clips.png" width="840" alt="The same clips listed in Synco's window on a Mac and in Synco on an Android phone">
</p>

## Why Synco

You copy a link on your Mac and need it on your phone, or a picture on your phone and need it on your Mac. Synco gives the two one shared clipboard: copy on one, paste on the other. The two devices find each other on your own network and talk directly, so nothing leaves it. They keep working after a reboot, a new Wi-Fi network or a changed IP address.

The Android side lives in [synco-android](https://github.com/OneAboveAll1964/synco-android).

## Features

### Copy on one, paste on the other

- **Text, rich text, links, images and files**, including whole folders from the Finder.
- **You choose the direction** for each device: both ways, Mac to phone only, phone to Mac only, or paused. Text, images and files can each be turned on and off in each direction.
- **Send text or files** to your phone straight from the menu bar.
- **Recent clips** are listed in the menu and in Settings, and one click copies one again.
- **Received files** land in `~/Downloads/Synco`, with a Reveal in Finder button in Settings.

### Private by design

- **Nothing leaves your local network.** Both devices announce themselves on it and connect directly.
- **Encrypted end to end.** Every connection is encrypted, and how the two sides talk is written down in [PROTOCOL.md](PROTOCOL.md), which is identical in both repositories.
- **Pair once.** You confirm a short fingerprint once per device, so nobody else on the network can pair with you.

### Reach your Mac from the phone

- **Control this Mac.** Tap **Control** in Synco on the phone to see this Mac's screen, hear its sound and use its mouse and keyboard. macOS asks you to allow Screen Recording and Accessibility for Synco first.
- **Stay awake.** Keep the Mac from sleeping so you can reach it at any time, even with the lid closed if you choose.

### Out of the way

- **Lives in the menu bar.** The menu shows your devices, what's being transferred and your recent clips. Synco is in the Dock only while its settings window is open.
- **Starts Shizuku for your phone.** Shizuku stops every time the phone reboots, and starting it needs adb. A paired phone that's plugged in can ask this Mac to run that one command for it.

## Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/general.png" alt="General settings: connected to a Pixel 10, the sync direction, this Mac's name and fingerprint, and opening at login"></td>
    <td><img src="docs/screenshots/device.png" alt="A paired phone's page: its status, its direction, and switches for the text, images and files that move each way"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/transfers.png" alt="Transfers: two files on their way to the phone, the size limit and the received files folder"></td>
    <td><img src="docs/screenshots/stay-awake.png" alt="Stay Awake: keeping the Mac awake, and awake with the lid closed"></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/menu.png" width="300" alt="The Synco menu with a connected phone, two transfers, recent clips and the sync direction"></td>
    <td align="center"><img src="docs/screenshots/pair.png" width="380" alt="The window with a QR code for pairing a phone"></td>
  </tr>
</table>

## Install

1. Download the **Synco** `.zip` from the [latest release](https://github.com/OneAboveAll1964/synco-macos/releases/latest) and unzip it.
2. Drag **Synco.app** to **Applications**.
3. Open it. It's signed ad hoc rather than with a paid Apple Developer ID, so the first time macOS says it can't check it. Open **System Settings › Privacy & Security**, scroll down and click **Open Anyway**. macOS remembers after that.

If it still refuses, clear the quarantine flag:

```bash
xattr -dr com.apple.quarantine /Applications/Synco.app
```

## First run

1. Open Synco on the Mac and on the phone.
2. Allow the local network prompt the first time. Without it the two devices can't see each other.
3. Each device offers to pair with the other. Approve on both, and check that the four-block fingerprint matches. That check is what stops someone else on the network pairing with you. To pair with a QR code instead, choose **Pair with QR Code…** in Synco's menu, then tap the scan button on the phone's **Service** screen and point the camera at the code.

If the menu bar icon doesn't appear, it's probably tucked behind the notch. Hold ⌘ and drag it somewhere visible; its position is remembered.

## Settings

Choose **Settings…** in Synco's menu.

| Page | What's there |
| --- | --- |
| General | Turning syncing on and off, the direction for devices that don't have their own, this Mac's name and fingerprint, and opening Synco at login |
| Devices | Your paired devices and the ones nearby. Each device has its own direction: both ways, Mac to phone only, phone to Mac only, or paused. Text, images and files can each be turned on and off in each direction. Changing it on either device changes it on the other, and a change made while disconnected is applied on the next connection |
| Recent Clips | What moved between your devices, newest first, with a button to copy any of it again |
| Transfers | Files on their way, the received files folder (`~/Downloads/Synco`), and the largest item to accept. Anything bigger is refused in both directions. Each device has its own limit and the smaller of the two wins. Pick **No limit** if you'd rather it never refuse anything |
| Stay Awake | Keeping this Mac awake. Staying awake with the lid closed asks for your administrator password once, because it changes a system power setting |
| Android Access | Letting a paired phone that's plugged in ask this Mac to run the one command that starts Shizuku. Synco runs nothing else, and only devices you've already paired can ask. It needs adb on this Mac, from Homebrew or the Android SDK |

## Good to know

- **The Android side has the harder job.** macOS lets an app read the clipboard whenever it likes, so this side simply works. Android only lets an app read the clipboard while it owns the window you're looking at, so the phone either flashes an invisible window for a few milliseconds to read a copy, which occasionally misses one, or uses Shizuku, which is more reliable but has to be restarted after each reboot. If a copy made on the phone doesn't appear here, the cause is almost always on that side; the [Android README](https://github.com/OneAboveAll1964/synco-android) explains the choice.
- **The devices can't see each other.** They must be on the same network, and some routers stop devices talking to each other. Guest networks usually do. If you denied the local network prompt, turn Synco back on under **System Settings › Privacy & Security › Local Network**.
- **A file didn't arrive.** It's probably larger than the limit on one of the two devices.
- **The App Sandbox is off.** Synco writes files you receive into a folder you choose and puts file URLs on the pasteboard so other apps can use them. Under the sandbox both become awkward and would need entitlements that give away more than they save. The app is signed with the hardened runtime and asks only for the network access it needs.

## Build from source

You need macOS 14 or later and a Swift toolchain.

```bash
git clone https://github.com/OneAboveAll1964/synco-macos.git
cd synco-macos
swift build
swift test
./Scripts/package-app.sh      # builds dist/Synco.app
./Scripts/install.sh          # and copies it to /Applications
```

Use the packaged app rather than the bare binary. macOS only grants local network access and login-item registration to a proper app bundle, and a loose executable isn't registered with the system, so its menu bar icon is unreliable.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the conventions, and [PROTOCOL.md](PROTOCOL.md) for how the two sides talk.

## Author

Synco is made by **[OneAboveAll1964](https://github.com/OneAboveAll1964)**.

## License

Synco is released under the MIT License with an attribution clause. See [LICENSE](LICENSE). You're free to use, change and redistribute Synco, including in your own products, as long as you credit the original author somewhere a user or reader can find it.
