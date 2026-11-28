#!/usr/bin/env bash

if ! command -v zenity >/dev/null; then
    message='Install Zenity with: sudo pacman -S zenity'
    printf '%s\n' "$message" >&2
    if command -v notify-send >/dev/null; then
        notify-send 'Hyprland shortcuts' "$message"
    fi
    exit 127
fi

# Hold the lock while the dialog is open. A second press closes that dialog.
: "${XDG_RUNTIME_DIR:?Run this inside your Hyprland session}"
exec 9>"$XDG_RUNTIME_DIR/hyprland-shortcuts.lock" || exit 1
if ! flock -n 9; then
    hyprctl eval 'hl.dispatch(hl.dsp.window.close({ window = "title:^Hyprland Shortcut Cheatsheet$" }))'
    exit $?
fi

# Read the running config each time so workspace, Caelestia, and custom
# bindings appear as soon as Hyprland loads them.
if ! shortcuts=$(python3 - <<'PYTHON'
import json
import subprocess
import os
import re
from collections import Counter
from pathlib import Path

modifiers = (
    (64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift"),
    (2, "Caps Lock"), (16, "Mod2"), (32, "Mod3"), (128, "Mod5"),
)
key_names = {
    "slash": "/", "super_l": "Left Super", "super_r": "Right Super",
    "mouse_up": "Scroll up", "mouse_down": "Scroll down",
    "mouse:272": "Left mouse button", "mouse:273": "Right mouse button",
}
modifier_bits = {label.lower(): bit for bit, label in modifiers}
modifier_bits["control"] = modifier_bits["ctrl"]

caelestia_actions = {
    "kbLauncher": "Toggle app launcher",
    "kbSession": "Open session menu",
    "kbShowSidebar": "Toggle sidebar",
    "kbClearNotifs": "Clear notifications",
    "kbShowPanels": "Show Caelestia panels",
    "kbLock": "Lock screen",
    "kbRestoreLock": "Start Caelestia and lock screen",
    "kbSleep": "Put computer to sleep",
    "kbNextWs": "Switch to next workspace",
    "kbPrevWs": "Switch to previous workspace",
    "kbNextWsGroup": "Switch 10 workspaces forward",
    "kbPrevWsGroup": "Switch 10 workspaces back",
    "kbMoveWinToWsNext": "Move window to next workspace",
    "kbMoveWinToWsPrev": "Move window to previous workspace",
    "kbMoveWinToWsSpecial": "Move window to special workspace",
    "kbMoveWinFromWsSpecial": "Move window back to regular workspace",
    "kbWindowCycleNext": "Focus next window",
    "kbWindowCyclePrev": "Focus previous window",
    "kbWindowGroupCycleNext": "Focus next window in group",
    "kbWindowGroupCyclePrev": "Focus previous window in group",
    "kbToggleGroup": "Toggle window grouping",
    "kbUngroup": "Remove window from group",
    "kbGroupLockActive": "Toggle lock on active window group",
    "kbWindowDecreaseWidth": "Make window narrower",
    "kbWindowIncreaseWidth": "Make window wider",
    "kbWindowDecreaseHeight": "Make window shorter",
    "kbWindowIncreaseHeight": "Make window taller",
    "kbMoveWindow": "Drag window",
    "kbResizeWindow": "Resize window with pointer",
    "kbCenterWindow": "Center window",
    "kbNormalizeWindow": "Resize and center window",
    "kbWindowPip": "Set up picture-in-picture window",
    "kbPinWindow": "Toggle window pin",
    "kbWindowFullscreen": "Toggle fullscreen",
    "kbWindowBorderedFullscreen": "Toggle maximize",
    "kbToggleWindowFloating": "Toggle floating window",
    "kbCloseWindow": "Close active window",
    "kbSpecialWs": "Toggle special workspace",
    "kbSystemMonitorWs": "Toggle system monitor workspace",
    "kbMusicWs": "Toggle music workspace",
    "kbCommunicationWs": "Toggle communication workspace",
    "kbTodoWs": "Toggle to-do workspace",
    "kbTerminal": "Open terminal",
    "kbBrowser": "Open browser",
    "kbEditor": "Open editor",
    "kbFileExplorer": "Open file manager",
    "kbAudioSettings": "Open audio settings",
    "kbScreenshot": "Take screenshot",
    "kbScreenshotFreeze": "Take screenshot with screen frozen",
    "kbScreenshotRegion": "Select a region to screenshot",
    "kbRecord": "Toggle screen recording",
    "kbRecordSound": "Toggle screen recording with audio",
    "kbRecordRegion": "Toggle recording a screen region",
    "kbColorPicker": "Pick a color and copy it",
    "kbMediaToggle": "Play or pause media",
    "kbMediaNext": "Skip to next track",
    "kbMediaPrev": "Go to previous track",
    "kbMediaStop": "Stop playback",
    "kbVolumeMute": "Toggle speaker mute",
    "kbClipboard": "Open clipboard history",
    "kbClipboardDel": "Delete an item from clipboard history",
    "kbClipboardPasteLatest": "Paste latest clipboard history item",
    "kbEmoji": "Open emoji picker",
}

workspace_actions = {
    "kbGoToWs": "Switch to workspace {}",
    "kbGoToWsGroup": "Switch to slot {} in current workspace group",
    "kbMoveWinToWs": "Move window to workspace {} and follow it",
    "kbMoveWinToWsGroup": "Move window to slot {} in current workspace group",
    "kbMoveWinToWsSilent": "Move window to workspace {} without switching",
}

# Read literal key settings from the installed Caelestia files, including
# overrides. Treat Lua as text and leave computed values for explicit labels.
config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
settings = {}
assignment = re.compile(r"^\s*(kb\w+)\s*=\s*(.*)$")
literal = r"""(?:"[^"\n]*"|'[^'\n]*')"""
for path in (config / "hypr/variables.lua", config / "caelestia/hypr-vars.lua"):
    try:
        source = path.read_text()
    except OSError:
        continue
    for line in source.splitlines():
        match = assignment.match(line)
        if not match:
            continue
        name, value = match.groups()
        value = value.split("--", 1)[0].strip().removesuffix(",").strip()
        if re.fullmatch(literal, value):
            settings[name] = [value[1:-1]]
        elif re.fullmatch(r"\{\s*(?:" + literal + r"\s*,?\s*)*\}", value):
            settings[name] = [item[1:-1] for item in re.findall(literal, value)]
        else:
            settings.pop(name, None)

def chord_id(chord):
    parts = [part.strip().lower() for part in chord.split("+")]
    return sum(modifier_bits.get(part, 0) for part in set(parts[:-1])), parts[-1]

labels = {}

def add_label(chord, action):
    entries = labels.setdefault(chord_id(chord), [])
    if action not in entries:
        entries.append(action)

if settings:
    for name, action in caelestia_actions.items():
        for chord in settings.get(name, []):
            add_label(chord, action)

    for name, action in workspace_actions.items():
        for modifier in settings.get(name, []):
            for number in range(1, 11):
                add_label(f"{modifier} + {number % 10}", action.format(number))

    for key in ("Left", "Down", "Up", "Right"):
        add_label(f"Super + {key}", f"Focus window {key.lower()}")
        add_label(f"Super + Shift + {key}", f"Move window {key.lower()}")

    for key, action in {
        "XF86AudioPlay": "Play or pause media",
        "XF86AudioPause": "Play or pause media",
        "XF86AudioNext": "Skip to next track",
        "XF86AudioPrev": "Go to previous track",
        "XF86AudioStop": "Stop playback",
        "XF86AudioMute": "Toggle speaker mute",
        "XF86AudioMicMute": "Toggle microphone mute",
        "XF86AudioRaiseVolume": "Turn volume up",
        "XF86AudioLowerVolume": "Turn volume down",
        "XF86MonBrightnessUp": "Increase screen brightness",
        "XF86MonBrightnessDown": "Decrease screen brightness",
        "Super + mouse:272": "Drag window",
        "Super + mouse:273": "Resize window with pointer",
    }.items():
        add_label(key, action)

# These bindings come from the user's hypr-user.lua.
add_label("Super + slash", "Toggle this cheatsheet")
for key, direction in zip("hjkl", ("left", "down", "up", "right")):
    add_label(f"Super + {key}", f"Focus window {direction}")
    add_label(f"Super + Shift + {key}", f"Move window {direction}")

def bind_id(bind):
    return bind.get("modmask", 0), (bind.get("key") or "").lower()

def default_submap(bind):
    return bind.get("submap") in (None, "", "reset")

def action_label(bind, occurrences):
    if bind.get("description"):
        return bind["description"]
    dispatcher = bind.get("dispatcher") or ""
    argument = bind.get("arg") or ""
    if dispatcher == "__lua":
        known = labels.get(bind_id(bind), []) if default_submap(bind) else []
        if len(known) == 1 and occurrences == 1:
            return known[0]
        if known:
            return "Possible actions: " + " / ".join(known)
        return "Action unavailable"
    if dispatcher == "exec" and argument:
        return f"Run {argument}"
    if dispatcher == "workspace":
        return f"Switch to workspace {argument}"
    if dispatcher in ("movetoworkspace", "movetoworkspacesilent"):
        ending = " without switching" if dispatcher.endswith("silent") else ""
        return f"Move window to workspace {argument}{ending}"
    return " ".join(part for part in (dispatcher, argument) if part) or "Action unavailable"


binds = json.loads(subprocess.check_output(["hyprctl", "-j", "binds"], text=True))
counts = Counter(bind_id(bind) for bind in binds if default_submap(bind))
rows = set()
for bind in binds:
    mask = bind.get("modmask", 0)
    keys = [label for bit, label in modifiers if mask & bit]
    key = bind.get("key") or ""
    if key:
        keys.append(key_names.get(key.lower(), key.upper() if len(key) == 1 else key))
    elif bind.get("keycode"):
        keys.append(f"Keycode {bind['keycode']}")
    elif bind.get("catch_all"):
        keys.append("Any key")
    else:
        keys.append("Unspecified key")

    shortcut = " + ".join(keys)
    if bind.get("release"):
        shortcut += " (release)"
    if bind.get("submap") not in (None, "", "reset"):
        shortcut += f" [{bind['submap']}]"

    action = action_label(bind, counts[bind_id(bind)])
    rows.add((" ".join(shortcut.splitlines()), " ".join(action.splitlines())))

# Put entries with action labels first and collapse identical rows.
for shortcut, action in sorted(rows, key=lambda row: (row[1] == "Action unavailable", row[0].casefold(), row[1])):
    print(shortcut)
    print(action)
PYTHON
); then
    zenity --error --text='Could not read live shortcuts from hyprctl -j binds.'
    exit 1
fi

if [[ -z $shortcuts ]]; then
    zenity --info --text='Hyprland reported no registered shortcuts.'
    exit 0
fi

mapfile -t rows <<< "$shortcuts"
zenity --list --title='Hyprland Shortcut Cheatsheet' --width=760 --height=580 \
    --column='Shortcut' --column='Action' -- "${rows[@]}" >/dev/null
result=$?
# Zenity returns 1 when the dialog is closed.
if [ "$result" -eq 1 ]; then
    exit 0
fi
exit "$result"
