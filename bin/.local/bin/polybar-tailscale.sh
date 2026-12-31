#!/bin/sh
# Polybar tailscale state: glyph + backend state; warn colour when not Running.
STATE=$(tailscale status --json 2>/dev/null | jq -r '.BackendState // empty' 2>/dev/null)
[ -n "$STATE" ] || exit 0
if [ "$STATE" = "Running" ]; then
	printf '󰒋 ts'
else
	printf '%%{F#f7768e}󰒋 ts:%s%%{F-}' "$STATE"
fi
