#!/bin/sh
# xss-lock notifier: fires when the screensaver activates after 5 min idle
# (xset s 300 60). xss-lock kills this script with SIGHUP on user activity
# (restores brightness) and with SIGTERM when the locker starts (1 min later).
dunstify -a xss-lock -u critical -t 54000 "Screen locks in 1 minute" "Move the mouse to cancel"
BRIGHT=$(brightnessctl get)
trap 'brightnessctl set "$BRIGHT" >/dev/null 2>&1; exit 0' HUP TERM INT
brightnessctl set "$(( $(brightnessctl max) / 3 ))" >/dev/null 2>&1
sleep 2147483647 &
wait
