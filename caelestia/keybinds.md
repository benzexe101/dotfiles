# Caelestia / Hyprland Keybind Cheatsheet

Source of truth: `~/.config/hypr/variables.lua` (defaults) + `~/.config/caelestia/hypr-vars.lua` (your overrides).
Actions defined in `~/.config/hypr/hyprland/keybinds.lua` — read-only, upstream owns it.

Mods are `SUPER` (Windows key), `ALT`, `CTRL`, `SHIFT`.

---

## Launching things

| Keys | Action | Variable |
|---|---|---|
| Tap `SUPER` | Launcher | `kbLauncher` |
| `SUPER + T` | Terminal | `kbTerminal` |
| `SUPER + W` | Browser | `kbBrowser` |
| `SUPER + C` | Editor | `kbEditor` |
| `SUPER + E` | File explorer | `kbFileExplorer` |
| `CTRL + ALT + V` | Audio settings | `kbAudioSettings` |

---

## Windows

| Keys | Action | Variable |
|---|---|---|
| `SUPER + Q` | Close window | `kbCloseWindow` |
| `SUPER + F` | Fullscreen | `kbWindowFullscreen` |
| `SUPER + ALT + F` | Maximize (keep borders) | `kbWindowBorderedFullscreen` |
| `SUPER + ALT + Space` | Toggle floating | `kbToggleWindowFloating` |
| `SUPER + P` | Pin window | `kbPinWindow` |
| `SUPER + ←→↑↓` | Move focus | — |
| `SUPER + SHIFT + ←→↑↓` | Move window | — |
| `SUPER + Z` | Drag window (mouse) | `kbMoveWindow` |
| `SUPER + X` | Resize window (mouse) | `kbResizeWindow` |
| `SUPER + drag LMB` | Drag window | — |
| `SUPER + drag RMB` | Resize window | — |
| `CTRL + SUPER + \` | Center window | `kbCenterWindow` |
| `CTRL + SUPER + ALT + \` | Normalize window | `kbNormalizeWindow` |
| `SUPER + ALT + \` | Picture-in-picture | `kbWindowPip` |

### Resizing

| Keys | Action | Variable |
|---|---|---|
| `SUPER + -` / `SUPER + ALT + ←` | Narrower | `kbWindowDecreaseWidth` |
| `SUPER + =` / `SUPER + ALT + →` | Wider | `kbWindowIncreaseWidth` |
| `SUPER + SHIFT + -` / `SUPER + ALT + ↑` | Shorter | `kbWindowDecreaseHeight` |
| `SUPER + SHIFT + =` / `SUPER + ALT + ↓` | Taller | `kbWindowIncreaseHeight` |

### Cycling & groups

| Keys | Action | Variable |
|---|---|---|
| `ALT + TAB` | Next window | `kbWindowCycleNext` |
| `SHIFT + ALT + TAB` | Previous window | `kbWindowCyclePrev` |
| `CTRL + ALT + TAB` | Next in group | `kbWindowGroupCycleNext` |
| `CTRL + SHIFT + ALT + TAB` | Previous in group | `kbWindowGroupCyclePrev` |
| `SUPER + ,` | Toggle group | `kbToggleGroup` |
| `SUPER + SHIFT + ,` | Lock active group | `kbGroupLockActive` |
| `SUPER + U` | Remove from group | `kbUngroup` |

---

## Workspaces

| Keys | Action | Variable |
|---|---|---|
| `SUPER + 1-0` | Go to workspace | `kbGoToWs` |
| `SUPER + ALT + 1-0` | Move window to workspace | `kbMoveWinToWs` |
| `CTRL + SUPER + 1-0` | Go to workspace group | `kbGoToWsGroup` |
| `CTRL + SUPER + ALT + 1-0` | Move window to ws group | `kbMoveWinToWsGroup` |
| `SUPER + scroll` / `CTRL + SUPER + ←→` / `SUPER + PgUp/PgDn` | Prev / next workspace | `kbPrevWs`, `kbNextWs` |
| `CTRL + SUPER + scroll` | Prev / next workspace group | `kbPrevWsGroup`, `kbNextWsGroup` |
| `SUPER + ALT + scroll` / `SUPER + ALT + PgUp/PgDn` / `CTRL + SUPER + SHIFT + ←→` | Move window to prev / next ws | `kbMoveWinToWsPrev`, `kbMoveWinToWsNext` |

### Named workspaces

| Keys | Action | Variable |
|---|---|---|
| `SUPER + S` | Special (scratchpad) | `kbSpecialWs` |
| `SUPER + ALT + S` / `CTRL + SUPER + SHIFT + ↑` | Move window to special | `kbMoveWinToWsSpecial` |
| `CTRL + SUPER + SHIFT + ↓` | Move window out of special | `kbMoveWinFromWsSpecial` |
| `SUPER + M` | Music workspace | `kbMusicWs` |
| `SUPER + D` | Communication workspace | `kbCommunicationWs` |
| `SUPER + R` | Todo workspace | `kbTodoWs` |
| `CTRL + SHIFT + Esc` | System monitor | `kbSystemMonitorWs` |

---

## Screenshots & recording

| Keys | Action | Variable |
|---|---|---|
| `Print` | Screenshot | `kbScreenshot` |
| `SUPER + SHIFT + S` | Screenshot (freeze screen) | `kbScreenshotFreeze` |
| `SUPER + SHIFT + ALT + S` | Screenshot region | `kbScreenshotRegion` |
| `CTRL + ALT + R` | Record | `kbRecord` |
| `SUPER + ALT + R` | Record with sound | `kbRecordSound` |
| `SUPER + SHIFT + ALT + R` | Record region | `kbRecordRegion` |
| `SUPER + SHIFT + C` | Color picker | `kbColorPicker` |

---

## Media & audio

| Keys | Action | Variable |
|---|---|---|
| `CTRL + SUPER + Space` | Play / pause | `kbMediaToggle` |
| `CTRL + SUPER + =` | Next track | `kbMediaNext` |
| `CTRL + SUPER + -` | Previous track | `kbMediaPrev` |
| `CTRL + SUPER + Backspace` | Stop | `kbMediaStop` |
| `SUPER + SHIFT + M` | Mute | `kbVolumeMute` |

Media keys (`XF86Audio*`, `XF86MonBrightness*`) are bound directly, not via variables — they work regardless.

---

## Shell & session

| Keys | Action | Variable |
|---|---|---|
| `SUPER + N` | Sidebar | `kbShowSidebar` |
| `SUPER + K` | Show all panels | `kbShowPanels` |
| `CTRL + ALT + C` | Clear notifications | `kbClearNotifs` |
| `CTRL + ALT + Delete` | Session menu | `kbSession` |
| **`CTRL + ALT + L`** | **Lock screen** (your override) | `kbLock` |
| `SUPER + ALT + L` | Restore lock | `kbRestoreLock` |
| `SUPER + SHIFT + L` | Sleep | `kbSleep` |

> Upstream default for `kbLock` is `SUPER + L`. Overridden because it was too easy to hit by accident.
> `SUPER + SHIFT + L` was **not** free — it's `kbSleep`. Check this table before reassigning anything.

---

## Clipboard & misc

| Keys | Action | Variable |
|---|---|---|
| `SUPER + V` | Clipboard history | `kbClipboard` |
| `SUPER + ALT + V` | Delete from clipboard | `kbClipboardDel` |
| `CTRL + SHIFT + ALT + V` | Paste latest | `kbClipboardPasteLatest` |
| `SUPER + .` | Emoji picker | `kbEmoji` |

---

# How to change a bind

**Changing an existing caelestia bind** → override the variable in `~/.config/caelestia/hypr-vars.lua`:

```lua
return {
    kbLock  = "CTRL + ALT + L",
    browser = "zen-browser",
}
```

One `return`, one table, comma between entries. A second `return` is a syntax error and the whole file silently fails to load.

Format rules:
- Mods and keysyms are **UPPERCASE** — `SUPER`, not `Super`
- Spaces around the `+` — `"SUPER + L"`, not `"SUPER+L"`
- Multiple bindings for one action: `{ "SUPER + L", "CTRL + ALT + L" }`

**Adding a brand new bind** → direct call in `~/.config/caelestia/hypr-user.lua`:

```lua
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("hyprshot -m region"))
```

Third argument options: `{ release = true }` (fires on key release), `{ repeating = true }` (holds down), `{ locked = true }` (works while screen locked).

**Apply changes:** `hyprctl reload`

**Only override what you want changed.** Anything you don't list inherits upstream defaults, including new binds added by future updates.

---

# Verifying

```fish
# The readable reference — all defaults
grep -n 'kb' ~/.config/hypr/variables.lua

# What's actually live right now, including your own additions
hyprctl binds

# Check a specific key
hyprctl binds | grep -B4 'key: L'
```

**Modmask decoder** (they add together):

| Value | Mod |
|---|---|
| 1 | SHIFT |
| 4 | CTRL |
| 8 | ALT |
| 64 | SUPER |

So 65 = SUPER+SHIFT, 68 = CTRL+SUPER, 72 = SUPER+ALT, 12 = CTRL+ALT, 76 = CTRL+SUPER+ALT.

`dispatcher: __lua` on every bind is normal — that's how Lua-registered binds report themselves, not an error.
