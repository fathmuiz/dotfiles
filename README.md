# dotfiles

My Fedora KDE Plasma setup, from stock Plasma to a wallpaper-driven rice.
Reference system: Fedora 45, Plasma 6.8, KWin 6.8, Wayland.

Inspired by [43PR](https://github.com/43PR) and
[Caelestia](https://github.com/caelestia-dots/shell): change the wallpaper and
the whole desktop, including the terminal toys, follows its palette.

## How the color sync works

[matugen](https://github.com/InioX/matugen) extracts a palette from the
wallpaper and renders the templates in `home/.config/matugen/templates/`:

- `skwd-klassy.colors` — Klassy window decoration colors
- `cava.config`, `peaclock.config` — regenerated app configs
- `cmatrix.colors`, `lavat.colors`, `pipes.colors`, `colors.json` (lyricsooo)
  — small palette files in `~/.cache/matugen/`

Generated files are not committed; the templates are the source of truth.
Wrapper functions in `.bashrc` register running `peaclock`, `cmatrix`,
`lavat`, `pipes.sh` and `drift` sessions, and `skwd-live-reload`
(`home/.local/bin/`) pushes the new palette into them live over their TTYs
(OSC 4 palette changes, or a clean restart for peaclock/lavat) without
closing the terminal.

## What is inside

- `home/.config/` — Plasma panels/widgets, KWin (Krohnkite tiling, effects,
  shortcuts), Klassy, kitty, drift, fastfetch, GTK, matugen
- `home/.local/bin/` — `skwd-live-reload` plus small helpers
  (Spotify keep-awake, power-profile switching, AudioRelay controls)
- `home/.config/systemd/user/` — user services for those helpers, plus
  disconnecting Cloudflare WARP at login
- `home/.local/share/kwin/scripts/spotify-opacity` — my KWin script that
  keeps Spotify at 80% opacity without freezing long sessions
- `wallpapers/` — the current wallpaper (via Wallhaven, `wallhaven-rdwjj7`)
- `packages.md` — everything that must be installed upstream instead of
  being vendored here (themes, icons, fonts, plasmoids, manual tools)

## Install

```sh
git clone <this repo> ~/Projects/dotfiles
cd ~/Projects/dotfiles
./install.sh --dry-run   # preview
./install.sh             # backs up replaced files to ~/.dotfiles-backup-<time>
```

Then install the pieces in `packages.md`, run
`matugen image ~/Pictures/Wallpapers/wallhaven-rdwjj7.jpg`, and log out and
back in. Add `--enable-services` to also enable the user services.

## Notes

- KDE panel layout is tied to monitor resolution/IDs, so expect to nudge
  panels after installing on different hardware.
- Weather widget location and all API keys/tokens are intentionally blank;
  fill in your own.
- Upstream themes, icons, plasmoids and tools keep their own licenses and
  are credited in `packages.md`; only my configs and scripts live here.
