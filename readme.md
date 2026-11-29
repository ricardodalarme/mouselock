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

The menu bar icon shows what is going on: a filled mouse (locked), an outlined
one (free), a faded one (paused), or a warning triangle (permission missing).

<p align="center">
  <img src="screenshot.png" width="720" alt="Mouselock's General and Apps settings"/>
</p>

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
