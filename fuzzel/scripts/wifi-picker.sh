#!/usr/bin/env bash
set -uo pipefail

# Make sure Wi-Fi is enabled before scanning for networks.
if ! nmcli radio wifi on >/dev/null 2>&1; then
  exit 0
fi

networks=$(nmcli --terse --escape no --fields SSID device wifi list --rescan no 2>/dev/null \
  | sed '/^$/d' \
  | sort -u)

# Refresh NetworkManager's cache without holding up the menu.
nmcli device wifi rescan >/dev/null 2>&1 </dev/null &

if [[ -z "$networks" ]]; then
  printf '%s\n' 'No Wi-Fi networks found' \
    | fuzzel --dmenu --prompt='Wi-Fi > ' --lines=1 >/dev/null
  exit 0
fi

ssid=$(printf '%s\n' "$networks" \
  | fuzzel --dmenu --prompt='Wi-Fi > ' --lines=6) || exit 0
[[ -n "$ssid" ]] || exit 0

# Let NetworkManager reuse an existing saved connection or join an open network.
if nmcli --wait 15 device wifi connect "$ssid" >/dev/null 2>&1; then
  exit 0
fi

# If the network needs a key, collect it without displaying the typed characters.
password=$(printf '\n' \
  | fuzzel --dmenu --password='*' --prompt='Password > ' --placeholder="Password for $ssid" --lines=1) || exit 0
[[ -n "$password" ]] || exit 0

nmcli --wait 15 device wifi connect "$ssid" password "$password" >/dev/null 2>&1
