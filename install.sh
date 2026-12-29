#!/usr/bin/env bash
# Install these dotfiles into $HOME. Existing files are backed up first.
# Usage: ./install.sh [--dry-run] [--enable-services]
set -euo pipefail
cd "$(dirname "$0")"
DRY_RUN=0; ENABLE_SERVICES=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --enable-services) ENABLE_SERVICES=1 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
install_file() {
  local src="$1" dest="$2"
  if [ "$DRY_RUN" = 1 ]; then echo "would install: $dest"; return; fi
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ]; then
    mkdir -p "$BACKUP$(dirname "${dest#$HOME}")"
    cp -a "$dest" "$BACKUP${dest#$HOME}"
  fi
  if grep -Iq . "$src"; then
    sed "s|__HOME__|$HOME|g" "$src" > "$dest"
  else
    cp "$src" "$dest"
  fi
  [ -x "$src" ] && chmod +x "$dest"
  echo "installed: $dest"
}
while IFS= read -r -d '' src; do
  install_file "$src" "$HOME/${src#home/}"
done < <(find home -type f -print0)
while IFS= read -r -d '' src; do
  install_file "$src" "$HOME/Pictures/Wallpapers/$(basename "$src")"
done < <(find wallpapers -type f -print0)
if [ "$DRY_RUN" = 0 ]; then
  systemctl --user daemon-reload || true
  if [ "$ENABLE_SERVICES" = 1 ]; then
    systemctl --user enable --now power-profile-auto.service spotify-keep-awake.service warp-off-at-login.service || true
  fi
  echo
  echo "Backups of replaced files: $BACKUP"
  echo "Next steps:"
  echo "  1. Install the packages listed in packages.md (Klassy, Krohnkite, plasmoids, themes, fonts)."
  echo "  2. Generate colors from the wallpaper:  skwd-helm apply ~/Pictures/Wallpapers/ww.jpg && matugen image ~/Pictures/Wallpapers/ww.jpg && skwd-live-reload"
  echo "  3. Reload running terminal toys:        skwd-live-reload"
  echo "  4. Log out and back in so Plasma/KWin pick up every setting."
fi
