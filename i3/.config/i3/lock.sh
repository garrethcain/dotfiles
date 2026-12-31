#!/bin/sh
pkill -x i3lock 2>/dev/null
pkill -x gtklock 2>/dev/null
exec i3lock --nofork -i /usr/share/backgrounds/lock-screen.png
