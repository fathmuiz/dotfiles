# dotfiles

My Fedora KDE Plasma setup, from stock Plasma to a wallpaper-driven rice.
Reference system: Fedora 45, Plasma 6.8, KWin 6.8, Wayland.

Inspired by [43PR](https://github.com/43PR) and
[Caelestia](https://github.com/caelestia-dots/shell): change the wallpaper and
the whole desktop, including the terminal toys, follows its palette.

![Wallpaper change demo](screenshots/demo.gif)

[Watch the full demo video](screenshots/demo.mp4) — drift plays a song while
cava and lyricsooo react, peaclock/pipes.sh/cmatrix/lavat recolor live across
three wallpapers and two desktops (Spiral + Tile), with float/wobbly and
Overview effects.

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
- `home/.local/share/kwin/scripts/music-layout-shortcut` — Meta+Alt+M toggles a floating drift/lyricsooo/cava/Spotify layout on any desktop
- `home/.local/share/kwin/scripts/spotify-opacity` — my KWin script that
  keeps Spotify at 80% opacity without freezing long sessions
- `wallpapers/` — my full wallpaper collection (38 images, compressed copies
  capped at 1920px wide so the repo stays light; originals via Wallhaven etc.)
- `patches/` — local fixes for tools installed outside `$HOME`
  (see `patches/README.md`)
- `packages.md` — everything that must be installed upstream instead of
  being vendored here (themes, icons, fonts, plasmoids, manual tools)
- `scripts/check.sh` — sanity-checks every shell/Python helper, JSON
  config, and KWin script in the repo; run it before opening a PR

## Install

```sh
git clone https://github.com/fathmuiz/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
./install.sh --dry-run   # preview
./install.sh             # backs up replaced files to ~/.dotfiles-backup-<time>
```

Then install the pieces in `packages.md`, run
`skwd-helm apply ~/Pictures/Wallpapers/ww.jpg` and
`matugen image ~/Pictures/Wallpapers/ww.jpg && skwd-live-reload`, and log out and
back in. Add `--enable-services` to also enable the user services.

## Shortcuts

These come from `home/.config/kglobalshortcutsrc` and apply after logging
out and back in. The tiling keys need Krohnkite and the wallpaper picker
needs skwd-wall-v2, both listed in `packages.md`.

| Keys | Action |
| --- | --- |
| `Meta+Alt+Space` | Maximize window (also `Meta+PgUp`) |
| `Meta+Alt+V` | Minimize window (also `Meta+PgDown`) |
| `Meta+F` | Toggle floating for the active window (Krohnkite) |
| `Meta+Shift+F` | Toggle floating for all windows (Krohnkite) |
| `Meta+H/J/K/L` | Focus window left/down/up/right (Krohnkite) |
| `Meta+Shift+H/J/K/L` | Move window left/down/up/right (Krohnkite) |
| `Meta+Ctrl+H/J/K/L` | Resize tile (Krohnkite) |
| `Meta+I` | Increase tile size (Krohnkite) |
| `Meta+Return` | Set active window as master (Krohnkite) |
| `Meta+R` | Rotate layout (Krohnkite) |
| `Meta+M` | Monocle layout (Krohnkite) |
| `Meta+Alt+M` | Toggle floating music layout (drift/lyricsooo/cava) |
| `Meta+X` | Open wallpaper picker (skwd-wall-v2) |
| `Meta+W` | Toggle Overview |
| `Meta+Shift+P` | Launch Spotify |
| `Ctrl+Alt+T` | Launch kitty |
| `Alt+B` | Launch Firefox |
| `Alt+F2` | Launch KRunner |

## Notes

- KDE panel layout is tied to monitor resolution/IDs, so expect to nudge
  panels after installing on different hardware.
- Weather widget location and all API keys/tokens are intentionally blank;
  fill in your own.
- Upstream themes, icons, plasmoids and tools keep their own licenses and
  are credited in `packages.md`; only my configs and scripts live here.

## Contributing

Bug reports, install fixes, and documentation improvements are welcome.
Please read [`CONTRIBUTING.md`](CONTRIBUTING.md) before opening an issue or
pull request, follow the [Code of Conduct](CODE_OF_CONDUCT.md), and report
security problems privately as described in [`SECURITY.md`](SECURITY.md).

> Note: `home/.local/share/color-schemes/SkwdKlassy.colors` and
> `home/.config/kitty/current-theme.conf` are tracked only as starting
> defaults. Both are regenerated on every wallpaper change, so local edits
> to them will be overwritten by matugen.
