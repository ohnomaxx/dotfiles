# Additional config mappings

- `noctalia/settings.toml` maps to `~/.local/state/noctalia/settings.toml`.
  Stop Noctalia before restoring. Review `eDP-1` and lock-screen geometry.
- `pacman/pacman.conf` maps to `/etc/pacman.conf`.
- `pacman/mirrorlists/*` maps to `/etc/pacman.d/*`.
  Generic CachyOS, v3, v4, and Arch lists are included; the v4 list is unused.

Use `./bootstrap.sh --noctalia` or `./bootstrap.sh --pacman` from the repo
root to preview these components; add `--apply` to restore them. `--all` selects
these plus all home components. Stop Noctalia before applying its settings.
Applying pacman files requires root. The script exits early with a sudo rerun
command when needed; it does not invoke sudo internally. Existing system files
are backed up before replacement.
Home backups go under `~/.dotfiles-backups/`; system backups go under
`/etc/.dotfiles-backups/`.

The enabled CachyOS v3 repositories require a compatible CPU and CachyOS
repository/signing-key setup. Sublime Text also requires its signing key.
Use the destination distribution's current key setup instructions. Review and
rerank mirrors for your location. No keyrings or `.pacnew` files are saved.
