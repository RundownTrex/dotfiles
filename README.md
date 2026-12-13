# Dotfiles

Personal Linux dotfiles managed with [chezmoi](https://www.chezmoi.io/), covering X11 (`i3`, `polybar`, `dunst`, `betterlockscreen`) and Wayland (`sway`, `hyprland`, `waybar`, `mako`, `swaylock`, `hyprlock`).

## Managed Files

- `~/.bashrc`
- `~/.config/`
  - **Window managers & compositors:** `sway`, `i3`, `hypr`, `picom.conf`
  - **Bars & launchers:** `waybar`, `polybar`, `i3blocks`, `rofi`, `wofi`
  - **Lockscreens, displays & autostart:** `swaylock`, `betterlockscreen`, `kanshi`, `autorandr`, `autostart`
  - **Notifications & screenshots:** `mako`, `dunst`, `flameshot`
  - **Shell, terminal & apps:** `fish`, `kitty`, `fastfetch`, `ranger`, `mpv`, `curd`, `gtk-3.0`, `gtk-4.0`, `mimeapps.list`
- `~/.local/bin/` — personal utility scripts (volume, brightness, screenshots, Bluetooth, power menu, etc.)

## Restore on a New Machine

Install `chezmoi`, then initialize and apply from `main`:

```bash
chezmoi init https://github.com/RundownTrex/dotfiles.git
chezmoi diff
chezmoi apply
```

Or in a single step:

```bash
chezmoi init --apply https://github.com/RundownTrex/dotfiles.git
```

## Useful Commands

Preview changes:

```bash
chezmoi diff
chezmoi status
chezmoi apply --dry-run
```

Apply changes to `$HOME`:

```bash
chezmoi apply
```

List managed files:

```bash
chezmoi managed
```

Edit a managed file:

```bash
chezmoi edit ~/.config/sway/config
```

Add or update files from `$HOME`:

```bash
chezmoi add ~/.config/sway
```

Open a shell in the source repository:

```bash
chezmoi cd
```
