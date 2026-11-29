<h1 align="center">
  <img src="Mouselock/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="110" alt=""/>
  <br>
  Mouselock
</h1>

<p align="center">
  Lock the mouse cursor to an area of the screen on macOS, from the menu bar.
</p>

## Why?

In League of Legends (and other games), the cursor is not held inside the game
in borderless mode, especially with more than one display. Mouselock keeps it
there.

## Features

- Lives in the menu bar and stays out of the Dock.
- Locks while chosen apps are in front, or always. Add any running app, or pick
  one from disk.
- Locks to a whole display, or to a custom area centered on it.
- Follows the game's window across displays, or sticks to a display you choose.
- <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> pauses and resumes from anywhere.
- Opens at login if you like.

The menu bar icon shows what is going on: a closed lock (locked), an open lock
(free), a pause sign, or a warning triangle (permission missing).

## Requirements

macOS 15 or later, on Apple silicon or Intel.

## Install

1. Download `Mouselock.dmg` from the
   [latest release](https://github.com/ricardodalarme/mouselock/releases/latest)
   and drag Mouselock into Applications.
2. The app is not notarized. If macOS refuses to open it, go to **System
   Settings → Privacy & Security** and choose **Open Anyway**.
3. Grant access under **System Settings → Privacy & Security → Accessibility**.
   Mouselock needs it to hold the cursor in place, and starts working as soon as
   it is granted.

If Mouselock is switched on in that list but still asks for access (typical after
updating), remove it with the **−** button and add it again.

### Upgrading from 0.x

Your resolution and activation choices are imported. Accessibility access is new,
so you will be asked for it once.

## Using it

Click the menu bar icon to choose where the cursor locks. For League of Legends,
the entry that ships with the app covers matches only, not the launcher. To add
another game, start it and pick it under **Add Running App**.

While Mouselock's own settings are in front, the cursor is always free. If a
custom area keeps you away from the menu bar, switch apps or press
<kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd>.

## Development

Open `Mouselock.xcodeproj` with Xcode 26 or later.

| Path                    | Contents                                              |
| ----------------------- | ----------------------------------------------------- |
| `Mouselock/`            | The app: SwiftUI views, app model, system integration |
| `Packages/MouselockKit` | Lock rules, geometry, settings and the event tap      |
| `Config/`               | Build settings and local signing overrides            |
| `scripts/`              | Packaging                                             |

```sh
swift test --package-path Packages/MouselockKit   # tests
swift format --in-place --recursive Mouselock Packages/MouselockKit  # format
scripts/build-dmg.sh                              # package a release
```

Builds are ad-hoc signed, so macOS forgets Accessibility access after every
rebuild. [`Config/Mouselock.xcconfig`](Config/Mouselock.xcconfig) explains how to
sign with your own certificate instead.

Pushing a `v*` tag drafts a release with the disk image attached.

## Tips

- [LinearMouse](https://linearmouse.org) removes mouse acceleration.

## Credits

Mouselock was created by [mxrlkn](https://github.com/mxrlkn/mouselock). The
rewrite draws on ideas and fixes from the community's pull requests and forks,
among them [sensitiky](https://github.com/mxrlkn/mouselock/pull/24),
[hgthaii](https://github.com/hgthaii/cage),
[gavinfehl](https://github.com/gavinfehl/mouselock),
[dylanmedlin](https://github.com/dylanmedlin/mouselock),
[cddqssc](https://github.com/cddqssc/mouselock),
[JamieJ5926](https://github.com/JamieJ5926/mouselock) and
[benburkhart1](https://github.com/benburkhart1/mouselock).

Released under the [MIT License](license).
