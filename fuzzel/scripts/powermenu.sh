#!/usr/bin/env bash
set -euo pipefail

choice=$(printf '%s\n' \
  '  Power off' \
  '  Reboot' \
  '󰒲  Suspend' \
  '󰍃  Log out' \
  | fuzzel --dmenu --prompt='Power > ' --lines=4)

case "$choice" in
  '  Power off') systemctl poweroff ;;
  '󰒲  Suspend') systemctl suspend ;;
  '󰍃  Log out') mmsg dispatch quit ;;
  '  Reboot') systemctl reboot ;;
esac
