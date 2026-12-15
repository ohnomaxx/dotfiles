# Dotfiles

Personal Git, shell, Vim, terminal, desktop, input-method, and editor settings.
A single repository keeps coordinated changes and machine setup together.
Downloaded plugins are installed from upstream; they are not submodules.

## Restore on a new machine

1. Clone this repository to a permanent location, such as `~/Projects/dotfiles`.
2. Review `packages-arch.txt` and install the packages for the applications you use.
   Package names target Arch/CachyOS; Noctalia availability depends on repositories.
3. Run `./bootstrap.sh --all` to preview, then add `--apply` to restore everything.
   Alternatively, select individual components, such as `--vim --tmux`.
   Existing files are moved into `~/.dotfiles-backups/restore.*`.
   Only individual files are linked; unrelated settings in those directories stay intact.
4. Run `bash ~/.vim/install-plugins.sh` to clone Pathogen and Vim plugins from GitHub.
   Node.js is required for Coc. Installing the packaged `ag` avoids a local source build.
5. Install desired Coc extensions with `:CocInstall NAME`; record their names in
   `coc-extensions.txt` for future machines.
6. Log out and back in to load desktop and shell settings.

The bootstrap does not install packages, download plugins, or restart applications.
Keep the repository in place: installed files are symlinks into it. Changes through
those links edit the repository, so review `git diff` before committing.

## Machine-specific settings

- `machines/cachyos-laptop/noctalia/settings.toml` is a snapshot of preferences currently
  stored in `~/.local/state/noctalia/settings.toml`. It contains `eDP-1` monitor and
  lock-screen geometry settings. It is included with `--noctalia` or `--all`.
  The snapshot replaces the local wallpaper photo with a solid color.
  Stop Noctalia and review/adapt the monitor settings before restoring.
- Niri's `home/.config/niri/cfg/display.kdl` contains a disabled example monitor block.
  Adapt it to the new machine rather than enabling it unchanged.
- Fish and Zsh optionally source CachyOS defaults, guarded for other distributions.
  Install the CachyOS configuration packages to reproduce their full behavior.
- Kitty uses BlexMono Nerd Font Mono (the IBM Plex Mono Nerd Font package).
- Niri starts Noctalia and fcitx5, and its shortcuts call the applications in the package list.
- The desktop component includes Clash Verge protocol associations and their URL handler.
  The handler requires Clash Verge at `/usr/bin/clash-verge`.
- Fcitx5 selects Rime. Its custom patches select the Luna Pinyin schemas and default to simplified characters.
- Sublime Text uses Maple Mono NF CN; install `maplemono-nf-cn-unhinted`.
- Coc uses `coc-clangd`; install Clang/clangd and restore the extension in `coc-extensions.txt`.
  The Vim component installs clangd's user settings to hide array indices and field names in aggregate initializers.
- Fuzzel uses the Dracula palette from https://github.com/dracula/fuzzel.
- Micro color themes are included; generated/downloaded syntax definitions are omitted.

## Included and excluded

`home/` mirrors destinations under your home directory. It includes Git, Vim, Bash,
Zsh, Fish, Kitty, Alacritty, Niri, Noctalia, Fcitx5, Micro, htop, Okular, tmux, Fuzzel (Dracula theme), Sublime Text, default
application associations, and XDG user-directory preferences.

Credentials, SSH keys, AWS files, keyrings, browser data, application sessions,
histories, caches, logs, generated Fish variables, package-provided Fish completions, binary dconf settings, Vim
plugin checkouts/builds, and old backup files are excluded. Add future config
files selectively; do not copy your whole home or `.config` directory here.

## Undo a restore

Remove only the symlinks created by the bootstrap, then move the corresponding
files back from the backup directory printed during installation. Files without
previous versions can simply have their symlinks removed.

## Additional settings and pacman repositories

`machines/cachyos-laptop/` contains your Noctalia settings and pacman files.
The bootstrap uses this directory directly; no machine selection is needed.
See [the file mappings](machines/cachyos-laptop/README.md).

```bash
./bootstrap.sh --help              # List components
./bootstrap.sh --vim --tmux        # Preview only Vim and tmux
./bootstrap.sh --vim --tmux --apply # Restore only Vim and tmux
./bootstrap.sh --noctalia --apply   # Restore Noctalia config and state
./bootstrap.sh --pacman            # Preview pacman files
./bootstrap.sh --all               # Preview everything, including pacman
./bootstrap.sh --all --apply       # Restore everything
```

Noctalia settings are copied to `~/.local/state/noctalia/settings.toml` because
Noctalia manages that file. Other home configs are symlinked.
`--pacman` (also included in `--all`) copies pacman files into `/etc` with root ownership and
backs up replaced files under `/etc/.dotfiles-backups/restore.*`. It does not
install packages or modify signing keys. The script never invokes sudo internally. If root is needed, it exits before
any changes and prints a sudo rerun command. When run via sudo, home files
are restored as the invoking user, using that user’s home directory.

With no component flags, the bootstrap prints help and does not restore anything.
Component restore does not install applications or Vim plugins.

Git settings at `~/.config/git/config` are restored with `--git` (or `--all`):
user name and email, Vim as the commit editor, and the `logt` alias.
Review the identity before restoring. No Git credentials are included.
