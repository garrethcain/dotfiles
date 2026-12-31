#!/bin/sh
# Tailscale tailnet switcher — rofi menu (Super+Shift+T)
# Profiles via `tailscale switch`, exit nodes via `tailscale set --exit-node`.
TS="tailscale"
THEME="$HOME/.config/rofi/powermenu/type-2/style-1.rasi"

# profiles: "ID tailnet account(*=active)"
PROFILES=$($TS switch --list 2>/dev/null | awk 'NR>1')
CURRENT=$(printf "%s\n" "$PROFILES" | awk '/\*$/ {print $2}')
[ -n "$CURRENT" ] && MESG="Active: $CURRENT" || MESG="No tailnet active"

MENU=""
for ID in $(printf "%s\n" "$PROFILES" | awk '{print $1}'); do
  NAME=$(printf "%s\n" "$PROFILES" | awk -v id="$ID" '$1==id {print $2}')
  if [ "$NAME" = "$CURRENT" ]; then
    MENU="${MENU}${NAME} *\n"
  else
    MENU="${MENU}${NAME}\n"
  fi
done

$TS status >/dev/null 2>&1 && MENU="${MENU}Disconnect\n" || MENU="${MENU}Connect\n"
MENU="${MENU}Exit node…"

CHOICE=$(printf "$MENU" | rofi -dmenu -i -p "Tailscale" -mesg "$MESG" -theme "$THEME")
[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
  "Disconnect") $TS down; dunstify -t 1500 -u low "Tailscale disconnected"; exit 0 ;;
  "Connect")    $TS up;   dunstify -t 1500 -u low "Tailscale connected";  exit 0 ;;
  "Exit node…") : ;;
  *)
    ID=$(printf "%s\n" "$PROFILES" | awk -v n="${CHOICE% \*}" '$2==n {print $1}')
    $TS switch --id "$ID" && dunstify -t 1500 -u low "Switched to ${CHOICE% \*}"
    exit 0 ;;
esac

# --- exit node submenu (for the active tailnet) ---
ENS=$($TS exit-node list 2>/dev/null | awk 'NR>1 && NF>=5 {print $3}')
EN_MENU="none (direct)\n"
for EN in $ENS; do EN_MENU="${EN_MENU}${EN}\n"; done
EN_MENU="${EN_MENU}allow LAN access: toggle"

ACTIVE=$($TS exit-node list 2>/dev/null | awk 'NR>1 && NF>=5 {print $3}')
LAN=$($TS debug prefs 2>/dev/null | grep -o "ExitNodeAllowLANAccess: [a-z]*")

EN_CHOICE=$(printf "$EN_MENU" | rofi -dmenu -i -p "Exit node" -mesg "$MESG — $LAN" -theme "$THEME")
[ -z "$EN_CHOICE" ] && exit 0

case "$EN_CHOICE" in
  "none (direct)") $TS set --exit-node= ;;
  "allow LAN access: toggle")
    CUR=$($TS debug prefs 2>/dev/null | grep -oE 'ExitNodeAllowLANAccess: (true|false)' | cut -d" " -f2)
    [ "$CUR" = "true" ] && $TS set --exit-node-allow-lan-access=false || $TS set --exit-node-allow-lan-access=true
    ;;
  *) $TS set --exit-node="$EN_CHOICE" --exit-node-allow-lan-access=true ;;
esac
dunstify -t 1500 -u low "Exit node: $EN_CHOICE"
