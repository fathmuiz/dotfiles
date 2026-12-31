# Security Policy

## Supported versions

Only the current `main` branch is supported. These dotfiles track a living
desktop setup, so fixes land on `main` and are not backported.

## Reporting a vulnerability

Please do not open a public issue for a security problem, and never paste
real API keys, tokens, or passwords into an issue or pull request.

Instead, report it privately through GitHub's private vulnerability
reporting for this repository (the **Security** tab, then **Report a
vulnerability**). If that option is not available to you, open an issue
that only says you have a security report and asks the maintainer to
contact you — without any technical details — and share the specifics
privately afterwards.

Useful things to include in a private report:

- Which file or script is affected (for example `install.sh` or a helper in
  `home/.local/bin/`).
- What an attacker could do with the problem, and what access they would
  need first.
- Steps to reproduce, ideally against a throwaway home directory.

## Scope

In scope: the install script, helper scripts, user services, and configs in
this repository — especially anything that could overwrite files outside
the backup step, leak credentials, or run unexpected code at login.

Out of scope: vulnerabilities in upstream projects listed in
[`packages.md`](packages.md) (report those to their own maintainers), and
the contents of `wallpapers/` and `screenshots/`, which are third-party
media excluded from the repo license.
