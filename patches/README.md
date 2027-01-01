# Patches

## pipes-resize.patch

Local fix for the upstream `pipes.sh` (installed at `/usr/local/bin/pipes.sh`,
outside `$HOME`, so `install.sh` cannot carry it). It makes the animation
survive terminal resizes: the `SIGWINCH` handler only sets a flag, and the
main loop re-reads the size with `stty size`, clears the screen, and
re-initializes the pipes.

Apply it after installing pipes.sh:

```sh
sudo cp /usr/local/bin/pipes.sh /usr/local/bin/pipes.sh.bak
sudo patch /usr/local/bin/pipes.sh < patches/pipes-resize.patch
```
