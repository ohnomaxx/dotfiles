#!/usr/bin/env bash
# Select components explicitly. Preview by default; --apply performs the restore.
set -euo pipefail

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
settings="$repo/machines/cachyos-laptop"
components=(bash zsh fish git vim kitty alacritty niri noctalia fcitx5 micro htop fuzzel sublime tmux okular desktop pacman)
selected=()
arguments=("$@")
apply=false

usage() {
  printf '%s\n' "Usage: $0 [--COMPONENT ... | --all] [--apply]" \
    "Components: ${components[*]}" \
    '  --desktop  Default applications and XDG user directories.' \
    '  --pacman   Repository config and mirrors (requires root when applying).' \
    '  --all      Select every component, including pacman.' \
    '  --apply    Back up existing files and install; otherwise preview only.'
}

# Validate all options before restoring anything.
while (($#)); do
  case "$1" in
    --apply) apply=true ;;
    --all) selected+=("${components[@]}") ;;
    -h|--help) usage; exit 0 ;;
    --*)
      component="${1#--}"
      if [[ " ${components[*]} " != *" $component "* ]]; then
        usage >&2; exit 2
      fi
      selected+=("$component") ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

if ((${#selected[@]} == 0)); then
  usage
  exit 0
fi

# Refuse before any changes if the selected restore needs root.
if "$apply" && [[ " ${selected[*]} " == *" pacman "* ]] && ((EUID != 0)); then
  printf 'Pacman restore needs root. Rerun:\n  ' >&2
  printf '%q ' sudo -- bash "$repo/bootstrap.sh" "${arguments[@]}" >&2
  printf '\n' >&2
  exit 1
fi

# Under sudo, restore home files as the invoking user, not into /root.
home_commands=()
if ((EUID == 0)) && [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != root ]]; then
  user_entry="$(getent passwd "$SUDO_USER")"
  IFS=: read -r _ _ _ _ _ HOME _ <<< "$user_entry"
  [[ -n "$HOME" ]] || { printf 'Cannot determine user home.\n' >&2; exit 1; }
  home_commands=(runuser -u "$SUDO_USER" --)
fi

# One backup directory per destination root, created only when needed.
declare -A backups=()

restore() {
  local mode="$1" source="$2" root="$3" relative="$4" destination="$3/$4"
  local -a run=()

  [[ "$mode" == system ]] || run=("${home_commands[@]}")
  if [[ "$mode" == link && -L "$destination" ]] && [[ "$(readlink -- "$destination")" == "$source" ]]; then
    return
  fi
  if [[ "$mode" != link && -f "$destination" && ! -L "$destination" ]] && cmp -s -- "$source" "$destination"; then
    return
  fi

  printf '%s %s -> %s\n' "$mode" "$source" "$destination"
  "$apply" || return 0

  # Preserve previous files, including symlinks, before replacing them.
  if [[ -e "$destination" || -L "$destination" ]]; then
    if [[ -z "${backups[$root]:-}" ]]; then
      "${run[@]}" mkdir -p -- "$root/.dotfiles-backups"
      backups[$root]="$("${run[@]}" mktemp -d "$root/.dotfiles-backups/restore.XXXXXXXX")"
      printf 'Backup: %s\n' "${backups[$root]}"
    fi

    "${run[@]}" mkdir -p -- "${backups[$root]}/$(dirname -- "$relative")"
    "${run[@]}" mv -- "$destination" "${backups[$root]}/$relative"
  fi

  "${run[@]}" mkdir -p -- "$(dirname -- "$destination")"

  case "$mode" in
    link) "${run[@]}" ln -s -- "$source" "$destination" ;;
    copy) "${run[@]}" cp -- "$source" "$destination" ;;
    system) install -o root -g root -m 644 -- "$source" "$destination" ;;
  esac
}

# Link files individually, preserving unrelated files in application directories.
link_home() {
  local path file

  for path in "$@"; do
    if [[ -d "$repo/home/$path" ]]; then
      while IFS= read -r -d '' file; do
        restore link "$file" "$HOME" "${file#"$repo/home/"}"
      done < <(find "$repo/home/$path" -type f -print0)
    else
      restore link "$repo/home/$path" "$HOME" "$path"
    fi
  done
}

# Each component owns its complete list of config paths.
restore_bash()      { link_home .bashrc .bash_profile .bash_logout; }
restore_zsh()       { link_home .zshrc; }
restore_fish()      { link_home .config/fish; }
restore_git()       { link_home .config/git; }
restore_vim()       { link_home .vimrc .vim .config/clangd/config.yaml; }
restore_kitty()     { link_home .config/kitty; }
restore_alacritty() { link_home .config/alacritty; }
restore_niri()      { link_home .config/niri; }
restore_fcitx5()    { link_home .config/fcitx5 .local/share/fcitx5/rime; }
restore_micro()     { link_home .config/micro; }
restore_htop()      { link_home .config/htop; }
restore_fuzzel()    { link_home .config/fuzzel; }
restore_sublime() {
  link_home \
    .config/sublime-text/Packages/User/Preferences.sublime-settings \
    '.config/sublime-text/Packages/User/Default (Linux).sublime-keymap'
}
restore_tmux()      { link_home .config/tmux; }
restore_okular()    { link_home .config/okularrc .config/okularpartrc; }
restore_desktop() {
  link_home .config/mimeapps.list .config/user-dirs.dirs .config/user-dirs.locale \
    .local/share/applications/clash-verge-handler.desktop
}

restore_noctalia() {
  link_home .config/noctalia

  # Copy state because Noctalia manages this file itself.
  restore copy "$settings/noctalia/settings.toml" "$HOME" .local/state/noctalia/settings.toml
}

restore_pacman() {
  local file

  # Install root-owned copies, with mirrors before pacman.conf.
  for file in "$settings/pacman/mirrorlists/"*; do
    restore system "$file" /etc "pacman.d/${file##*/}"
  done

  restore system "$settings/pacman/pacman.conf" /etc pacman.conf
}

# Run each selected component once, even when flags overlap with --all.
declare -A done=()
for component in "${selected[@]}"; do
  [[ -z "${done[$component]:-}" ]] || continue
  "restore_$component"
  done[$component]=true
done

if ! "$apply"; then
  printf '\nPreview only. Add --apply to install.\n'
fi
