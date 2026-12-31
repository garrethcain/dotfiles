#!/bin/sh
case "$1" in
  vol-up)   pamixer -i 5 ;;
  vol-down) pamixer -d 5 ;;
  mute)     pamixer -t ;;
  mic)
    pamixer --default-source -t
    if pamixer --default-source --get-mute >/dev/null; then dunstify -t 900 -u low "Mic muted"; else dunstify -t 900 -u low "Mic live"; fi
    exit 0 ;;
  bri-up)   brightnessctl set +5% ;;
  bri-down) brightnessctl set 5%- ;;
esac
case "$1" in
  vol-*) V=$(pamixer --get-volume); M=""; [ "$(pamixer --get-mute)" = "true" ] && M="(muted)"; dunstify -t 1000 -u low -h int:value:"$V" "Volume $M" ;;
  mute)   V=$(pamixer --get-volume); M=""; [ "$(pamixer --get-mute)" = "true" ] && M="(muted)"; dunstify -t 1000 -u low -h int:value:"$V" "Volume $M" ;;
  bri-*)  B=$(brightnessctl info | grep -oP '\(\d+%\)' | tr -d '(%)'); dunstify -t 1000 -u low -h int:value:"$B" "Brightness" ;;
esac
