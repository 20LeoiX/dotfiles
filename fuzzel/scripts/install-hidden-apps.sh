#!/usr/bin/env bash
set -euo pipefail

fuzzel_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
apps_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"

mkdir -p "$apps_dir"
shopt -s nullglob

for source in "$fuzzel_dir"/applications/hidden/*.desktop; do
  name="${source##*/}"
  target="$apps_dir/$name"

  if [[ -e "$target" && ! -L "$target" ]]; then
    printf 'Skipping existing desktop file: %s\n' "$target" >&2
    continue
  fi

  ln -sfn "$source" "$target"
done
