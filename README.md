# dotfiles — Dell XPS 9320 (Debian 13 / i3)

GNU Stow layout. Clone and stow (creates symlinks into `$HOME`):

    git clone git@github.com:garrethcain/dotfiles.git ~/dotfiles
    stow -d ~/dotfiles -t ~ <package>   # or: stow -t ~ */ (from inside ~/dotfiles)

Packages: `i3 autorandr polybar rofi picom dunst gammastep ghostty kitty nvim
htop i3status gtk shell zsh x11 git bin`

- `bin` contains only shell scripts and links at **file level** into the real
  `~/.local/bin` directory (binaries are installed, not tracked — ghostty is
  built on-device; see the XPS 9320 note in the Obsidian vault).
- `autorandr` is replication-critical: every display profile (`docked`,
  `docked-usbc`, `docked-closed`, `docked-usbc-closed`, `mobile`) plus the
  `postswitch` hook. Saved profiles must have their `crtc` lines stripped (see
  the postswitch header comment for why).

## Machine specifics (Dell XPS 9320)

| Item | Value |
|---|---|
| Battery in status bars | `BAT0` |
| Mobile DPI | 120 (docked 144 via autorandr postswitch) |
| Ghostty font-size | 12 |
| External monitor ports | direct USB-C = `DP-1`, Thunderbolt dock = `DP-3` |

Behaviour implemented in these configs (2026-12-31): odd workspaces
(1,3,5,7,9) → `primary` output, even (2,4,6,8,10) → `eDP-1` — assignments
survive the DP-1/DP-3 port flip via `primary`; idle ladder 5 min dim+toast
(`i3/lock-warn.sh` via xss-lock `--notifier`) → 6 min i3lock → 8 min DPMS;
polybar modules weather/media/mic/tailscale from `bin/polybar-*.sh`.

Provenance: derived from a retired Surface Pro 7 build — full build recipe and
gotcha history live in the Obsidian vault (XPS9320-Debian note).

## Deliberately NOT tracked

Secrets and mutable state stay out of this public repo:

    .config/opencode/   (auth + host config)
    .config/obsidian/   (LiveSync credentials)
    .config/mozilla/    (browser profiles)
    .config/herdr/      (may hold tokens)
    .config/{Iriun,Perplexity,copyq,pulse,dconf,procps,xfce4,systemd}/
    ~/.ssh/, keyrings, ~/.local/bin binaries

Audit anything new with `grep -rniE 'token|secret|password|api[_-]?key'` before
committing — this repo is public.
