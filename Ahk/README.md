<p align="center">
  <img src="assets/winmove.png" alt="WinMove Logo" width="128" />
</p>

<h1 align="center">WinMove</h1>

<p align="center">
  Control your windows and virtual desktops effortlessly, with both keyboard and mouse.
</p>

---

**WinMove** is a lightweight suite of [AutoHotkey v2](https://www.autohotkey.com/) scripts for Windows that streamlines window manipulation, `CapsLock`-based keyboard navigation, and virtual desktop management—including smart support for multi-monitor setups.

<p align="center">
  <img src="screenshot.png" alt="WinMove Overview Window" width="760" />
</p>

## Features

- **Free window moving & resizing**: drag or resize any window without aiming for the title bar or window borders.
- **Instant virtual desktops**: switch desktops or move windows with a shortcut, via a title-bar context menu, or by pushing the mouse against the outer edges of your monitors.
- **Centered keyboard navigation (`CapsLock`)**: navigate with arrow keys and manage tabs without leaving the home row (`CapsLock` still works normally when pressed on its own).
- **Smart multi-monitor detection**: edge-based desktop switching automatically detects your display layout and only triggers on outer screen edges.
- **Quiet background operation**: runs in the Windows system tray with an overview/settings window, quick toggle for `Alt`-based shortcuts, and optional launch at Windows startup.

## Requirements

- **Windows 10 / 11**
- **[AutoHotkey v2.0](https://www.autohotkey.com/)** installed on your system

## Installation & Usage

1. Clone or download this repository.
2. Keep `VirtualDesktopAccessor.dll` in the same folder as the scripts.
3. Double-click `main.ahk` to start WinMove in the background (or pass `--show` to open the overview window right away):

```powershell
AutoHotkey64.exe main.ahk --show
```

An icon appears in the system tray:
- **Left-click**: open the WinMove window (shortcut reference and settings).
- **Right-click**: toggle `Alt` shortcuts, restart, or quit.

> **Start with Windows**: check *"Launch automatically at Windows startup"* in the WinMove window to create a shortcut in your Windows Startup folder.

## Shortcuts

### Window Management

| Shortcut | Action |
| :--- | :--- |
| `Alt + Left Click` | Move the window under the cursor |
| `Esc` *(while dragging)* | Cancel and restore the window to its original position |
| `Alt + Right Click` | Resize the window under the cursor |

### Virtual Desktops

| Shortcut / Gesture | Action |
| :--- | :--- |
| `CapsLock + 1` to `9` | Switch directly to the corresponding virtual desktop |
| `CapsLock + Alt + 1` to `9` | Move the active window to the corresponding desktop |
| `CapsLock + =` / `CapsLock + -` | Switch to the next / previous virtual desktop |
| `CapsLock + Right Click` *(title bar)* | Open a menu to send the window to any virtual desktop |
| `Push mouse` *(left / right edges)* | Switch to the previous / next desktop on outer monitor edges |

### Navigation & Editing (`CapsLock`)

| Shortcut | Action |
| :--- | :--- |
| `CapsLock + H` / `N` / `J` / `K` | Arrow keys `↑` / `↓` / `←` / `→` |
| `CapsLock + U` / `I` | `Enter` / `Backspace` |
| `CapsLock + W` | Next tab (`Ctrl + Tab`) |
| `CapsLock + Q` | Close tab (`Ctrl + W`) |
| `CapsLock + S` | Save (`Ctrl + S`) |

## Configuration

The `winmove.ini` file stores whether `Alt`-based shortcuts (`Alt + click` and `CapsLock + Alt + 1–9`) are enabled:

```ini
[Hotkeys]
AltEnabled=1
```

You can toggle this setting at any time from the WinMove window or the system tray menu; changes are applied live to all child scripts without restarting.

## Project Structure

```text
.
├── main.ahk                   # Entry point, GUI window, tray menu, and child script lifecycle
├── winMove.ahk                # Window dragging (Alt + Left Click)
├── winResize.ahk              # Window resizing (Alt + Right Click)
├── control_keys.ahk           # CapsLock shortcuts, virtual desktops, and Raw Input edge switching
├── VirtualDesktopAccessor.dll # Library used to interact with Windows virtual desktops
├── winmove.ini                # Persistent configuration
├── screenshot.png             # Overview window screenshot
└── assets/
    ├── winmove.png            # Application logo
    └── winmove.ico            # Windows / system tray icon
```
