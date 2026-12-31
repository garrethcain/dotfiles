#!/bin/sh
# Polybar mic indicator: visible only when muted.
# pamixer prints true/false and ALWAYS exits 0 (see XPS notes) — test the string.
MUTED=$(pamixer --default-source --get-mute 2>/dev/null)
[ "$MUTED" = "true" ] && printf '%%{F#f7768e}󰍭 mic%%{F-}'
exit 0
