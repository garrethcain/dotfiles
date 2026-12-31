#!/bin/sh
# Polybar now-playing: playerctl. Empty output hides the module.
STATUS=$(playerctl status 2>/dev/null)
[ -n "$STATUS" ] || exit 0
TITLE=$(playerctl metadata --format '{{ artist }} – {{ title }}' 2>/dev/null)
[ -n "$TITLE" ] || TITLE=$(playerctl metadata --format '{{ title }}' 2>/dev/null)
[ -n "$TITLE" ] || exit 0
TITLE=$(printf '%s' "$TITLE" | cut -c1-42)
if [ "$STATUS" = "Playing" ]; then
	printf '󰐊 %s' "$TITLE"
else
	printf '󰏤 %s' "$TITLE"
fi
