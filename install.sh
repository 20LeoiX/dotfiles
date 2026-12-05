#!/usr/bin/env bash
# Safely install this repository's configuration as links in the current user's home.
set -Eeuo pipefail
umask 077

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--dry-run | --help]

Install the included configs from ./dots under ~/.config and Wallpapers under ~/Pictures.
Existing files and folders at install locations are moved into a private,
timestamped backup under ~/.local/state/dotfiles-backups before replacement.
USAGE
}

dry_run=0
case "${1:-}" in
"") ;;
--dry-run) dry_run=1 ;;
--help | -h)
  usage
  exit 0
  ;;
*)
  usage >&2
  exit 2
  ;;
esac
if (($# > 1)); then
  usage >&2
  exit 2
fi

if [[ -z "${HOME:-}" || ! -d "$HOME" ]]; then
  printf 'Error: HOME must name an existing directory.\n' >&2
  exit 1
fi

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dotfiles_dir="$repo_dir/dots"

# Each entry maps one repository directory to its standard user config path.
sources=(mango mangobar fish foot fuzzel fastfetch Wallpapers)
destinations=(
  "$HOME/.config/mango"
  "$HOME/.config/mangobar"
  "$HOME/.config/fish"
  "$HOME/.config/foot"
  "$HOME/.config/fuzzel"
  "$HOME/.config/fastfetch"
  "$HOME/Pictures/Wallpapers"
)

for source in "${sources[@]}"; do
  if [[ ! -d "$dotfiles_dir/$source" ]]; then
    printf 'Error: required source directory is missing: %s\n' "$dotfiles_dir/$source" >&2
    exit 1
  fi
done

declare -a backup_paths=()
declare -a installed=()
backup_root=""
completed=0

rollback() {
  status=$?
  trap - EXIT
  if ((status != 0 && completed == 0)); then
    printf 'Install failed; rolling back changes made by this run.\n' >&2
    for ((i = ${#destinations[@]} - 1; i >= 0; i--)); do
      dest=${destinations[i]}
      if [[ ${installed[i]:-0} == 1 && -L "$dest" && "$(readlink "$dest")" == "${dotfiles_dir}/${sources[i]}" ]]; then
        rm "$dest" || printf 'Could not remove new link: %s\n' "$dest" >&2
      fi
      backup=${backup_paths[i]:-}
      if [[ -n "$backup" && -e "$backup" || -n "$backup" && -L "$backup" ]]; then
        if [[ ! -e "$dest" && ! -L "$dest" ]]; then
          mv "$backup" "$dest" || printf 'Could not restore backup: %s\n' "$backup" >&2
        else
          printf 'Destination changed during rollback; original remains backed up at: %s\n' "$backup" >&2
        fi
      fi
    done
  fi
  exit "$status"
}
trap rollback EXIT

for i in "${!sources[@]}"; do
  source_path="$dotfiles_dir/${sources[i]}"
  dest="${destinations[i]}"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$source_path" ]]; then
    printf 'Already linked: %s\n' "$dest"
    continue
  fi
  if ((dry_run)); then
    if [[ -e "$dest" || -L "$dest" ]]; then
      printf 'Would back up %s, then link it to %s\n' "$dest" "$source_path"
    else
      printf 'Would link %s to %s\n' "$dest" "$source_path"
    fi
    continue
  fi

  parent="$(dirname "$dest")"
  mkdir -p "$parent"
  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ -z "$backup_root" ]]; then
      backup_parent="$HOME/.local/state/dotfiles-backups"
      mkdir -p "$backup_parent"
      stamp="$(date '+%Y%m%d-%H%M%S')"
      backup_root="$backup_parent/$stamp-$$"
      suffix=0
      while ! mkdir "$backup_root" 2>/dev/null; do
        ((suffix += 1))
        backup_root="$backup_parent/$stamp-$$-$suffix"
      done
      chmod 700 "$backup_root"
    fi
    backup="$backup_root/$i-${sources[i]}"
    mv "$dest" "$backup"
    backup_paths[i]="$backup"
  fi
  ln -s "$source_path" "$dest"
  installed[i]=1
  printf 'Installed: %s -> %s\n' "$dest" "$source_path"
done

completed=1
if [[ -n "$backup_root" ]]; then
  printf 'Previous files are backed up in: %s\n' "$backup_root"
fi
printf 'Dotfiles installation complete.\n'
