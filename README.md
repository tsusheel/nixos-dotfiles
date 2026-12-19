# nixos-dotfiles

Personal **NixOS + Home Manager** flake configuration (`nixos-25.05`) using **Hyprland**, **Waybar**, **Ghostty**, **Rofi**, **SwayNC**, and **Neovim**.

## Repository Structure

```text
nixos-dotfiles/
├── flake.nix                  # Flake inputs (nixpkgs, home-manager) and host output
├── flake.lock                 # Pinned input revisions
├── home.nix                   # Home Manager config (symlinks + Git)
├── nixos/
│   ├── configuration.nix      # System packages, services, desktop, power, networking
│   └── hardware-configuration.nix
├── config/                    # Out-of-store symlinked into ~/.config/
│   ├── ghostty/
│   ├── hypr/                  # Hyprland (hosts/ per-machine configs), hypridle, hyprlock, scripts
│   ├── imv/
│   ├── nvim/                  # Kickstart-based Neovim config + lazy-lock.json
│   ├── rofi/
│   ├── swaync/
│   └── waybar/                # Config, style, and helper scripts
└── applications/              # Brave PWA .desktop entries, symlinked into ~/.local/share/applications/
```

## Fresh Setup

1. Clone this repository to `~/nixos-dotfiles` (Home Manager expects this exact path in [home.nix](home.nix)):
   ```bash
   git clone <repo-url> ~/nixos-dotfiles
   cd ~/nixos-dotfiles
   ```

2. On a new machine, replace the hardware config with the one generated for that machine:
   ```bash
   cp /etc/nixos/hardware-configuration.nix ~/nixos-dotfiles/nixos/hardware-configuration.nix
   ```

3. Update user/machine-specific values if needed:
   - Username, home directory, and Git identity in [home.nix](home.nix)
   - User account, timezone/locale, and packages in [nixos/configuration.nix](nixos/configuration.nix)
   - Create a host config under `config/hypr/hosts/<hostname>.conf` (monitors, workspaces, device overrides — see [config/hypr/hosts/nixos.conf](config/hypr/hosts/nixos.conf)) and symlink it:
     ```bash
     ln -s hosts/<hostname>.conf ~/nixos-dotfiles/config/hypr/local.conf
     ```
     (`config/hypr/local.conf` is gitignored so each machine points to its own file without dirtying git status.)

4. Apply the configuration (enable flakes for the bootstrap command if not already enabled):
   ```bash
   sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos \
     --extra-experimental-features 'nix-command flakes'
   ```
   After the first switch, flakes are enabled permanently.

5. Reboot or log out and select the **Hyprland** session in SDDM.

## Day-to-Day Usage

```bash
# Apply configuration changes
sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos

# Update nixpkgs and home-manager in flake.lock
nix flake update --flake ~/nixos-dotfiles

# Reclaim disk space from old generations
sudo nix-collect-garbage -d
```

### How dotfiles are linked

`config/*` and `applications/*.desktop` use Home Manager's `mkOutOfStoreSymlink`:
- Edits inside `config/` apply immediately without rebuilding (just reload the app, e.g. `hyprctl reload`).
- Adding or removing a `.desktop` file in `applications/` requires running `sudo nixos-rebuild switch`.
- Individual `.desktop` files are symlinked (not the whole `applications/` folder) so apps like Brave can still manage their own files and `mimeapps.list`.

## Wallpapers

Images and runtime state live **outside** the repo so cycling wallpapers never dirties `git status` and Nix doesn't copy image assets into `/nix/store`:

- **Wallpapers folder:** `~/Wallpapers/` (`.jpg` and `.png`, sorted alphabetically)
- **Runtime state:** `~/.local/state/hypr/`
  - `current-wallpaper` — symlink to the active wallpaper
  - `wallpaper-index` — current index in the sorted list

Setup on a fresh machine:
```bash
mkdir -p ~/Wallpapers ~/.local/state/hypr
# copy your .jpg / .png wallpapers into ~/Wallpapers/
~/.config/hypr/scripts/change-wallpaper.sh forward
```

- **Cycle forward / backward:** `Super + W` / `Super + Shift + W` (via [change-wallpaper.sh](config/hypr/scripts/change-wallpaper.sh))
- **Startup & lock screen:** both [hyprland.conf](config/hypr/hyprland.conf) (`swww`) and [hyprlock.conf](config/hypr/hyprlock.conf) read `~/.local/state/hypr/current-wallpaper`.

## Other Setup Notes

### Screenshots
Screenshots save to `~/Pictures/Screenshots/` via `hyprshot`. Create the directory once on a new machine:
```bash
mkdir -p ~/Pictures/Screenshots
```

### Neovim
- Uses [Kickstart.nvim](config/nvim/init.lua) with `lazy.nvim` (plugins auto-install on first launch).
- `lua-language-server`, `stylua`, `gcc`, `gnumake`, `ripgrep`, `fd`, and `unzip` are installed via NixOS rather than Mason.
- `lspconfig` attaches directly to Nix-installed servers (`lua_ls` by default).

### Tailscale & SSH
- Both `services.tailscale` and `services.openssh` are enabled; `tailscale0` is a trusted firewall interface.
- After the first switch, authenticate Tailscale:
  ```bash
  sudo tailscale up
  ```
- Consider setting `PasswordAuthentication = false` in [nixos/configuration.nix](nixos/configuration.nix) once SSH keys are configured.

### Power Management
- `services.tlp` manages CPU scaling and battery charge thresholds (`40%`–`80%` on `BAT0`).

### `imv` Quick File Binds
- `m` copies the current image to `~/temp/moved/`
- `d` copies the current image to `~/temp/trash/`
- Directories are created automatically when pressed.

### Git & GitHub CLI
- Git user config and the `gh` credential helper are declared in [home.nix](home.nix).
- Authenticate once on a new machine with `gh auth login`.

### Keyboard
- `kb_options = ctrl:swapcaps` is enabled in [config/hypr/hyprland.conf](config/hypr/hyprland.conf) (Left Ctrl and Caps Lock are swapped).

## Hyprland Keybinds

| Shortcut | Action |
| --- | --- |
| `Super + Enter` | Open Ghostty |
| `Super + B` | Open Brave |
| `Super + Y` / `Super + X` | Open YouTube / X (Brave app window) |
| `Super + E` | Open Nautilus |
| `Super + R` | Open Rofi app launcher |
| `Super + C` | Close active window |
| `Super + V` | Toggle floating |
| `Super + P` / `Super + J` | Pseudo / toggle split (dwindle) |
| `Super + L` | Lock screen (`hyprlock`) |
| `Super + M` | Exit Hyprland |
| `Super + W` / `Super + Shift + W` | Next / previous wallpaper |
| `Super + Q` | Region screenshot (save) |
| `Super + Shift + Q` | Region screenshot (clipboard only) |
| `Super + Arrows` | Move focus |
| `Super + [0-9]` | Switch workspace |
| `Super + Shift + [0-9]` | Move window to workspace |
| `Super + S` / `Super + Shift + S` | Toggle / move to scratchpad |
| `Super + LMB` / `Super + RMB` | Move / resize window |
