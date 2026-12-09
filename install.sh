#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
target="${XDG_CONFIG_HOME:-$HOME/.config}"
preview=0
explicit_target=0
zen_profile=
while (( $# )); do
  case "$1" in
    --dry-run) preview=1 ;;
    --target|--zen-profile)
      if (( $# < 2 )); then printf '%s requires a directory\n' "$1" >&2; exit 2; fi
      if [[ "$1" == --target ]]; then target=$2; explicit_target=1; else zen_profile=$2; fi
      shift
      ;;
    -h|--help)
      echo 'Usage: ./install.sh [--dry-run] [--target CONFIG_DIRECTORY] [--zen-profile PROFILE_DIRECTORY]'
      exit 0
      ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
  esac
  shift
done

if (( EUID == 0 )); then echo 'Run as the desktop user.' >&2; exit 1; fi
if [[ -n "$zen_profile" && ! -d "$zen_profile" ]]; then
  printf 'Zen profile does not exist: %s\n' "$zen_profile" >&2
  exit 1
fi
target=$(realpath -m -- "$target")
case "$target" in
  /|"$root"|"$root"/*) echo 'Choose a config directory outside this repository.' >&2; exit 2 ;;
esac

options=(-rlpt --omit-dir-times --itemize-changes)
if (( preview )); then
  options+=(--dry-run)
else
  mkdir -p -- "$target"
  backup_base="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-restore"
  mkdir -p -- "$backup_base"
  backup=$(mktemp -d "$backup_base/visual.XXXXXX")
  printf 'Overwritten files will be saved in %s\n' "$backup"
fi

config_backup=()
zen_backup=()
if (( ! preview )); then
  config_backup=(--backup "--backup-dir=$backup/config")
  zen_backup=(--backup "--backup-dir=$backup/zen")
fi
rsync "${options[@]}" "${config_backup[@]}" -- "$root/config/" "$target/"

if [[ -n "$zen_profile" ]]; then
  rsync "${options[@]}" "${zen_backup[@]}" -- "$root/zen/" "$zen_profile/"
  stylesheet_pref='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
  if [[ "$(awk '/toolkit\.legacyUserProfileCustomizations\.stylesheets/ {last=$0} END {print last}' "$zen_profile/user.js" 2>/dev/null || true)" != "$stylesheet_pref" ]]; then
    if (( preview )); then
      echo 'Would enable custom Zen stylesheets in user.js'
    else
      if [[ -f "$zen_profile/user.js" ]]; then
        mkdir -p "$backup/zen"
        cp -p -- "$zen_profile/user.js" "$backup/zen/user.js"
      fi
      printf '\n%s\n' "$stylesheet_pref" >>"$zen_profile/user.js"
    fi
  fi
fi

if (( ! preview && ! explicit_target )) && command -v omarchy >/dev/null; then
  omarchy theme set vantablack
  omarchy icons set papercraft
fi
