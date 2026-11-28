#!/bin/bash
# Auto-fullscreen + cursor-clamp for GeForce NOW.
#
# Part 1 (existing): auto-fullscreen on window open. Workaround for
# fullscreen/confine_pointer windowrule fields not being reachable from
# the legacy hyprlang .conf backend in Hyprland 0.55.2. Uses the
# Hyprland event socket (stable, dispatcher-based) instead.
#
# Part 2 (new): cursor clamp. Hyprland 0.55.x has known issues where
# pointer confinement doesn't reliably hold across monitor boundaries
# on multi-monitor setups (see hyprwm/Hyprland discussion #14501 and
# issue #4464). Rather than depend on that protocol path, this polls
# cursor position while GFN is focused and snaps it back in bounds if
# it strays onto another monitor.

sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

# --- Part 1: auto-fullscreen on open ---
(
    socat -U - UNIX-CONNECT:"$sock" | while read -r line; do
        if [[ "$line" == openwindow* ]]; then
            # Event format: openwindow>>ADDRESS,WORKSPACE,CLASS,TITLE
            class=$(echo "$line" | cut -d',' -f3)
            if [[ "$class" == "GeForceNOW" ]]; then
                sleep 0.3   # let the window fully map before dispatching
                hyprctl dispatch fullscreen 0
            fi
        fi
    done
) &

# --- Part 2: cursor clamp while GFN is running ---
while true; do
    # Check if GFN process is alive and has a fullscreen window
    gfn_mon=$(hyprctl clients -j | python3 -c "
import json,sys
clients=json.load(sys.stdin)
gfn=[c for c in clients if c['class']=='GeForceNOW' and c['fullscreen']]
if gfn:
    print(gfn[0]['monitor'])
" 2>/dev/null)

    if [[ -n "$gfn_mon" ]]; then
        bounds=$(hyprctl monitors -j | python3 -c "
import json,sys
mons=json.load(sys.stdin)
mid=int('$gfn_mon')
m=[x for x in mons if x['id']==mid][0]
x=m['x']; y=m['y']; w=m['width']; h=m['height']
print(f'{x} {y} {w} {h}')
")
        read MON_X MON_Y MON_W MON_H <<< "$bounds"

        pos=$(hyprctl cursorpos)
        x=$(echo "$pos" | cut -d',' -f1 | tr -d ' ')
        y=$(echo "$pos" | cut -d',' -f2 | tr -d ' ')
        newx=$x; newy=$y
        (( x < MON_X )) && newx=$MON_X
        (( x >= MON_X + MON_W )) && newx=$((MON_X + MON_W - 1))
        (( y < MON_Y )) && newy=$MON_Y
        (( y >= MON_Y + MON_H )) && newy=$((MON_Y + MON_H - 1))
        if [[ "$newx" != "$x" || "$newy" != "$y" ]]; then
            hyprctl dispatch movecursor "$newx" "$newy"
        fi
    fi
    sleep 0.02
done
