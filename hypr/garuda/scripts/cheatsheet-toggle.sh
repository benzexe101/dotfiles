#!/bin/sh
if pgrep -f 'foot -a cheatsheet' > /dev/null; then
    pkill -f 'foot -a cheatsheet'
else
    foot -a cheatsheet -T 'Keybinds' -- \
        bat --paging=always --style=plain "$HOME/.config/caelestia/keybinds.md"
fi
