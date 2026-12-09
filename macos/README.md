# Paper Notebook for macOS

A native Mac app for [Paper Notebook](../README.md): the same notebook, with the things a Mac app should have.

<img src="AppIcon-1024.png" width="128" alt="Paper Notebook app icon">

**[⬇ Download the latest release](https://github.com/vasylhlodan/paper-notebook/releases/latest/download/PaperNotebook-macOS.zip)** (universal, macOS 13+). Unzip it, drag it to Applications, then right-click → Open the first time.

<img src="../docs/screenshots/mac-app.png" alt="Paper Notebook for macOS" width="100%">

## What the Mac app adds

| | |
|---|---|
| **Native window** | Transparent titlebar with the traffic lights over a dark strip; real macOS full screen (⌃⌘F); remembers its size and position. |
| **Menu bar** | File, Edit, View, Go, Write and Window menus with standard shortcuts (see below). The Edit menu brings macOS **Dictation** and **Emoji & Symbols**. |
| **Your notes are files** | Every notebook is saved as JSON in `~/Library/Application Support/Paper Notebook/Data/`, so Time Machine backs it up. |
| **Native dialogs** | Export to Markdown, back up, restore and upload fonts use the macOS save and open panels. Printing uses the macOS print dialog. |
| **Writing timer** | A macOS **notification** when time is up, even if the app is hidden, and a countdown **badge on the Dock icon** (`12m`, `⏸`). |
| **Haptics** | A light tap on Force Touch trackpads when a page turns. |
| **Works offline** | All 16 fonts (Latin + Cyrillic) are bundled inside the app. No network needed. |
| **Universal** | One app for Apple Silicon and Intel Macs, macOS 13 Ventura or later. About 3 MB. |

## Keyboard shortcuts (menu bar)

| Shortcut | Action | Shortcut | Action |
|---|---|---|---|
| ⌘N | New notebook | ⌘F / ⌘K | Find |
| ⇧⌘N | All notebooks | ⇧⌘F | Find tags |
| ⇧⌘W | Open / close the cover | ⌘] / ⌘[ | Next / previous page |
| ⌘P | Print | ⌘T | Today's page |
| ⇧⌘E | Export as Markdown | ⌘D | Bookmark this spread |
| ⌥⌘S | Back up notebook | ⇧⌘D | Add index tab |
| ⌘1 / ⌘2 | Book view / Scroll view | ⌥⌘1–4 | Type · Pen · Highlighter · Eraser |
| ⌘L | Desk lamp | ⌥⌘T | Writing timer… |
| ⌘, | Fonts, paper & covers | ⌥⌘. | Stop timer |
| ⌃⌘F | Full screen | ⌘/ | Keyboard shortcuts help |

All of the notebook's own single-key shortcuts (P, H, E, L, V, W…) work too.

## Build it yourself

Requires Xcode (or the Command Line Tools) and Python 3.

```bash
cd macos
./build.sh              # → macos/build/Paper Notebook.app
./build.sh --install    # also copy it to /Applications
./build.sh --zip        # also make build/PaperNotebook-macOS.zip
./build.sh --test       # launch in self-test mode (temporary data) and print a report
```

The build compiles `Sources/main.swift` for arm64 and x86_64, bundles `../index.html` with the fonts (`tools/bundle_fonts.py`), makes the icon from `AppIcon-1024.png`, and signs the app ad hoc.

### Opening a downloaded copy

Builds that aren't notarized by Apple are blocked by Gatekeeper on other Macs. The first time, **right-click the app → Open → Open**. Alternatively, clear the quarantine flag with `xattr -dr com.apple.quarantine "/Applications/Paper Notebook.app"`. A notarized release needs an Apple Developer ID.

## How it works

The app is a small AppKit shell (`Sources/main.swift`, about 450 lines) around a `WKWebView` that loads the same `index.html` as the website. Changes to the notebook reach both at once.

- A script injected before the page loads restores notebooks from the JSON files and mirrors every save back to disk.
- The page talks to the app through `window.webkit.messageHandlers.paper` (save dialogs, print, timer, haptics, full screen).
- The menu bar calls the notebook through `window.paper.*`.
- In a normal browser none of this exists, and the web app behaves exactly as before.

Developer tools: run with `PAPER_DEVTOOLS=1` and right-click → Inspect Element.
