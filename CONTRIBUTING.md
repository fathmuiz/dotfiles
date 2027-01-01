# Contributing

Thanks for taking an interest in these dotfiles. This is a personal Fedora
KDE Plasma setup, so the bar for merging is "does this fix a real problem or
make the setup easier to reproduce on another machine?" Pure taste changes
to my own desktop will probably stay in your fork — and that is fine, forks
are encouraged.

## Before you start

- Read the [README](README.md) notes and [`packages.md`](packages.md) first.
  Themes, icons, plasmoids, and tools listed there are installed upstream on
  purpose and are not vendored in this repo.
- Search the existing issues before opening a new one.
- For anything bigger than a small fix, open an issue first so we can agree
  on the approach before you spend time on it.

## Making a change

1. Fork the repo and create a branch from `main`.
2. Keep the change small and focused: one concern per pull request.
3. Test the install path the way a stranger would:

   ```sh
   ./install.sh --dry-run
   ```

   For changes to `install.sh` itself, also run it against a throwaway
   home directory and confirm existing files are backed up before they are
   replaced.
4. Sanity-check what you touched by running `./scripts/check.sh`. It
   parses every shell and Python helper, the JSON configs, and the KWin
   scripts in this repo.
5. If the change is visual, attach a before/after screenshot to the pull
   request.

## What not to commit

- API keys, tokens, passwords, or filled-in weather locations. Those fields
  are intentionally blank in this repo.
- Generated matugen output. The templates under
  `home/.config/matugen/templates/` are the source of truth; rendered files
  in `~/.cache/matugen/` are not committed.
- Absolute paths from your own machine. Use the same placeholder style the
  existing configs use so `install.sh` can fill in the real home directory.
- Wallpapers or demo media you do not have the rights to share. The images
  already in `wallpapers/` and `screenshots/` are excluded from the repo
  license (see [`LICENSE`](LICENSE)).

## Commits and pull requests

- Write commit messages in professional English, in the conventional style
  this repo already uses, for example `fix(shortcuts): drop stale entries`
  or `docs(readme): add shortcut table`.
- Prefer several small, sequential commits over one large one, each safe on
  its own.
- Fill in the pull request template: what changed, why, and how you tested
  it.

## Reporting problems

- Bugs and install issues: use the bug report template and include your
  Fedora, Plasma, and KWin versions plus the exact steps that failed.
- Security problems: do not open a public issue. Follow
  [`SECURITY.md`](SECURITY.md) instead.
- Behavior problems: see the [Code of Conduct](CODE_OF_CONDUCT.md).
