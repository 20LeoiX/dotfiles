#!/usr/bin/env bash
set -euo pipefail

choice=$(printf '%s\n' \
  '  Power off' \
  '󰒲  Suspend' \
  '󰍃  Log out' \
  | fuzzel --dmenu --prompt='Power > ' --lines=3)

case "$choice" in
  '  Power off') systemctl poweroff ;;
  '󰒲  Suspend') systemctl suspend ;;
  '󰍃  Log out') mmsg dispatch quit ;;
esac
