#!/bin/sh
# Polybar weather: Open-Meteo current conditions (no API key), 15-min cache.
# Mermaid Beach, Gold Coast QLD (user-confirmed 2026-12-31). Stale cache
# survives network failures.
CACHE="$HOME/.cache/polybar/weather.json"
LAT=-28.0366
LON=153.4417
mkdir -p "${CACHE%/*}"
if [ ! -s "$CACHE" ] || [ -n "$(find "$CACHE" -mmin +15 2>/dev/null)" ]; then
	curl -sfm 5 "https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=temperature_2m,weather_code" \
		-o "$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"
fi
[ -s "$CACHE" ] || { printf ' 󰖐 --°'; exit 0; }
TEMP=$(jq -r '.current.temperature_2m // empty' "$CACHE")
CODE=$(jq -r '.current.weather_code // empty' "$CACHE")
[ -n "$TEMP" ] || { printf ' 󰖐 --°'; exit 0; }
case "$CODE" in
	0) ICON="󰖙" ;;                          # clear
	1|2) ICON="󰖕" ;;                        # mainly clear / partly cloudy
	3) ICON="󰖐" ;;                          # overcast
	45|48) ICON="󰖑" ;;                      # fog
	51|53|55|56|57) ICON="󰖗" ;;             # drizzle
	61|63|65|66|67|80|81|82) ICON="󰖗" ;;    # rain / showers
	71|73|75|77|85|86) ICON="󰖝" ;;          # snow
	95|96|99) ICON="󰖚" ;;                   # thunderstorm
	*) ICON="󰖐" ;;
esac
printf '%s %.0f°' "$ICON" "$TEMP"
