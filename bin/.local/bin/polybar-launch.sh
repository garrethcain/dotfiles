#!/bin/sh
# Single-flight lock: lid-watch, i3 restarts and manual runs can overlap,
# and pkill-then-launch races used to stack duplicate bars.
# Backgrounded polybars must close fd 9 (9>&-): inheriting the locked fd
# made them hold the lock forever and every later run silently exited at
# flock, so monitor changes were never picked up.
exec 9>"$HOME/.cache/polybar-launch.lock"
flock -n 9 || exit 0
pkill -9 -x polybar 2>/dev/null
sleep 0.4

# Bind bars to monitors that are active right now, X primary first. The
# dock's MST outputs get new names across boots (DP-3-x -> DP-4-x) and the
# second screen may be either a second external or the laptop panel, so no
# output name is hardcoded; [bar/secondary] takes it via PB_SEC.
ACTIVE=$(xrandr --listactivemonitors | awk 'NR > 1 {print $NF}')
PRIM=$(xrandr --listactivemonitors | awk 'NR > 1 && $2 ~ /\*/ {sub(/^[+*]+/, "", $2); print $2}')

MONS=$PRIM
for m in $ACTIVE; do
  [ "$m" = "$PRIM" ] && continue
  MONS="$MONS $m"
done

EDP=
set --
for m in $MONS; do
  case $m in
    eDP-*) EDP=$m ;;
    *) set -- "$@" "$m" ;;
  esac
done

if [ $# -gt 0 ]; then
  PB_EXT="$1" polybar --reload main-ext >/dev/null 2>&1 9>&- &
  if [ $# -gt 1 ]; then
    PB_SEC="$2" polybar --reload secondary >/dev/null 2>&1 9>&- &
    # Two externals active AND the panel is on (docked-open layout): the
    # panel used to end up with no bar at all, so give it a secondary
    # instance too. Reusing the section (not main-edp) keeps the tray on
    # main-ext only.
    if [ -n "$EDP" ]; then
      PB_SEC="$EDP" polybar --reload secondary >/dev/null 2>&1 9>&- &
    fi
  else
    SEC=$EDP
    if [ -n "$SEC" ]; then
      PB_SEC="$SEC" polybar --reload secondary >/dev/null 2>&1 9>&- &
    fi
  fi
else
  polybar --reload main-edp >/dev/null 2>&1 9>&- &
fi
