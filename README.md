# ClickRipple

Ripple animation on every mouse click — free, lightweight, and native.

![macOS 12+](https://img.shields.io/badge/macOS-12%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.5-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## Install

### Homebrew

```bash
brew tap n0xer90/tap
brew install --cask clickripple
```

### Download

Grab the latest `.app.zip` from [Releases](https://github.com/n0xer90/ClickRipple/releases), unzip, and drag to Applications.

> Unsigned app — right-click → Open on first launch.

### Build from source

```bash
git clone https://github.com/n0xer90/ClickRipple.git
cd ClickRipple
chmod +x build.sh && ./build.sh
open build/ClickRipple.app
```

## Features

- Shows a ripple animation circle on every mouse click
- Runs silently in the menu bar — no dock icon
- 7 color options (blue, red, green, purple, orange, pink, white)
- 3 size options (small, medium, large)
- Optional right-click highlighting
- Toggle on/off with one click
- Remembers your preferences between launches
- Zero dependencies — pure Swift + AppKit
- Works across all Spaces and fullscreen apps

## How It Works

ClickRipple monitors global mouse events via `NSEvent.addGlobalMonitorForEvents`. On each click, it creates a small transparent overlay window at the cursor position and runs a Core Animation ripple: a filled circle fades out while an outer ring expands and dissolves. The window is removed after the animation completes (~0.5s).

No accessibility permissions required.

## License

MIT
