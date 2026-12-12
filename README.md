# my-arch-rice

A cohesive **Tokyo Night** Arch Linux + **Hyprland (Lua `0.57+`)** desktop rice tuned specifically for a hybrid Intel/NVIDIA laptop (**Dell Precision 5550** — Comet Lake i7 + Quadro T1000 Mobile + 4K UHD+ panel + multi-monitor setup), paired with custom terminal TUIs, Waybar interactive pills, hardware power tuning, EasyEffects speaker DSP, and 4K/5K Tokyo Night & Neon City wallpapers.

---

## Visual Aesthetic & Palette

Everything shares the **Tokyo Night** color scheme and **Hack Nerd Font Mono** across compositor borders, Waybar, terminal, launcher, notifications, lockscreen, viewers, and TUIs:

| Role | Hex | Preview |
| :--- | :--- | :--- |
| Background | `#1a1b26` | Deep night canvas |
| Surface / Alt | `#24283b` | Cards, hover & pill surfaces |
| Foreground | `#c0caf5` | Primary text |
| Muted | `#565f89` | Inactive / secondary labels |
| Blue Accent | `#7aa2f7` | Active workspace, borders, focus |
| Cyan | `#7dcfff` | Clock, monitors, battery charging |
| Purple | `#bb9af7` | Audio, wallpapers, now playing |
| Green | `#9ece6a` | Battery healthy, VPN connected, git adds |
| Yellow | `#e0af68` | Backlight, temperature, night light (`4500K`) |
| Red | `#f7768e` | Critical battery, performance profile, DND, power |

---

## Repository Layout

```text
my-arch-rice/
├── install.sh          # Interactive/flag installer (--dotfiles, --packages, --system, --all)
├── config/             # User app configs (~/.config/*)
│   ├── hypr/           # hyprland.lua, hypridle.conf, hyprlock.conf, monitors.conf, workspaces.conf
│   ├── waybar/         # Top bar JSONC, Tokyo Night CSS, interactive pills
│   ├── kitty/          # GPU-accelerated terminal config
│   ├── fuzzel/ & anyrun/ # Instant application launchers
│   ├── mako/           # Notification daemon + [mode=do-not-disturb]
│   ├── swayosd/        # Volume & brightness OSD bar
│   ├── easyeffects/    # Waves MaxxAudioPro-style speaker & Bluetooth EQ DSP presets
│   ├── mpv/ swayimg/ zathura/ # Lightweight Tokyo Night Wayland viewers + mimeapps.list
│   ├── yazi/ btop/ cava/ fastfetch/ bat/ # CLI/TUI styling
│   ├── cliamp/         # Terminal YouTube Music client config (sanitized)
│   ├── yt-dlp/         # JS runtime override for YouTube Music extraction
│   └── gtk-3.0/ gtk-4.0/ qt6ct/ Kvantum/ kdeglobals # Unified dark GTK + Qt theming
├── home/               # ~/.zshrc, ~/.nanorc, ~/.gitconfig (delta side-by-side diffs)
├── local/bin/          # Custom Bash/Python TUI utilities & Waybar backends
├── system/             # /etc drop-ins (TLP, NVIDIA PM, s2idle, ZRAM, quiet boot) + root scripts
└── wallpapers/         # 12 Tokyo Night & Neon City 4K/5K wallpapers
```

---

## Core Components

### 1. Compositor, Idle, Lock & Clamshell (`config/hypr/`)
- **Hyprland Lua (`hyprland.lua`)**:
  - Dynamically parses `monitors.conf` and `workspaces.conf` so `nwg-displays` and `~/.local/bin/hypr-monitors` stay compatible.
  - Tuned Bezier animations (`easeOutExpo`, `easeOutQuint`, `slidefade 20%` workspaces, `popin 88%` windows) + Waybar/Anyrun blur.
  - Terminal window swallowing (`enable_swallow = true` for `kitty`, excluding floating TUI classes like `floating-tui`, `power-tui`, `yazi-tui`, `cava-tui`, `settings-tui`, `hypr-cheatsheet`, `ytm-tui`).
  - `idle_inhibit = "focus"` for `ytm-tui` and `cliamp` so watching/focusing the music player keeps the screen awake.
  - Clamshell handling via `lid-handler`: closing the lid only disables `eDP-1` when an external monitor is attached.
- **Lock & Idle (`hyprlock.conf`, `hypridle.conf`)**:
  - Blurred current wallpaper lockscreen (`~/.local/state/wallpaper/lockscreen`), dim at `240s`, lock at `300s`, DPMS off at `420s`, suspend at `900s`.

### 2. Waybar Top Bar (`config/waybar/`)
Interactive pills with Pango tooltips (`&amp;`-escaped) and RTMIN real-time signaling:
- **Left**: Workspaces (`1..10`), focused window title.
- **Center**: Clock (`󰥔`) + interactive calendar tooltip.
- **Right**:
  - `custom/nowplaying` (`signal: 8`): Reads `cliamp` IPC or `playerctl`; left-click play/pause, scroll prev/next, right-click opens YouTube Music (`ytm-tui`).
  - `tray` & `custom/updatespacman`: System tray (`udiskie`, `kdeconnect`) and Pacman update badge.
  - `backlight`, `pulseaudio`, `network`, `custom/vpn` (`signal: 10`), `bluetooth`: Middle-click audio toggles EasyEffects MaxxAudio EQ; clicks open `wifi-menu`, `vpn-menu`, `bt-menu`.
  - `cpu`, `temperature`, `memory`, `battery`: Clicks open `btop` or `battery-mode` Power & Perf Studio.
  - `custom/profile` (`signal: 9`): 1-click cycling (`Battery 󰌪` → `Balanced ⚖` → `Performance ⚡`), powered via `NOPASSWD` `power-tune`.
  - `custom/nightlight` (`signal: 11`) & `custom/dnd` (`signal: 12`): Toggle `hyprsunset` (`4500K`) and Mako Do-Not-Disturb / restore last alert.
  - `custom/monitors`, `custom/wallpaper`, `custom/cheatsheet`, `custom/power`: Quick switchers, 5-page keybind guide, and session menu.

### 3. Custom TUI & Rice Scripts (`local/bin/`)
Every interactive panel runs inside a centered floating Kitty class (`floating-tui`, `power-tui`, `settings-tui`, `yazi-tui`, `cava-tui`, `ytm-tui`, `hypr-cheatsheet`):

| Script | Purpose |
| :--- | :--- |
| `launcher` | Instant launcher favoring `fuzzel`, falling back to `anyrun` |
| `hypr-monitors` | Multi-monitor preset switcher (`extend-left`, mirror, single, laptop-only) + `nwg-displays` hook |
| `wallpaper` | `awww` wallpaper picker, random next, state persistence & `hyprlock` background sync |
| `wifi-menu` | Fast `iwctl` (`iwd`) interactive Wi-Fi scanner & connector |
| `vpn-menu` + `vpn-ctl` | WireGuard (`.conf`), OpenVPN (`.ovpn`), Cloudflare WARP (`wgcf`), & Proton VPN manager |
| `bt-menu` | `bluetoothctl` scan, pair, connect, trust TUI |
| `battery-mode` + `power-tune` | Live CPU governor, Intel EPP, Turbo toggle, `max_perf_pct`, ACPI platform profile & BAT0 charge thresholds |
| `settings` | Unified Settings Hub wrapping `settings-tui` + all rice modules |
| `audio-eq` | Toggle / status check for EasyEffects speaker DSP (`MaxxAudioPro`-inspired EQ + multiband + limiter) |
| `night-light` | `hyprsunset` (`4500K`) toggle, state restore & Waybar signal `11` |
| `dnd-toggle` | Mako `do-not-disturb` toggle, alert restore & Waybar signal `12` |
| `color-pick` | `hyprpicker -a -n` hex picker with colored desktop toast |
| `screenshot` | `grim` + `slurp` + `satty` annotation + clipboard copy |
| `clip-menu` | Searchable `cliphist` history picker |
| `hypr-cheatsheet` | 5-page keyboard & CLI reference (`SUPER + /` or `F1`) |
| `youtube-music` & `yt-dlp` | Terminal YouTube Music (`cliamp`) + `yt-dlp` `web_music` & `bun` JS runtime wrapper |
| `sync-time` | NTP sync helper (`systemd-timesyncd` + hardware RTC sync) |

### 4. Keybindings Cheat Sheet

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Space` / `SUPER + R` | App launcher (`fuzzel` / `anyrun`) |
| `SUPER + Q` | Kitty terminal |
| `SUPER + E` / `SUPER + SHIFT + E` | Dolphin / Yazi terminal file manager |
| `SUPER + I` | Settings Hub (`settings`) |
| `SUPER + Y` | YouTube Music TUI (`cliamp`) |
| `SUPER + SHIFT + M` | Monitor layout TUI (`hypr-monitors`) |
| `SUPER + SHIFT + W` / `ALT + W` | Wallpaper picker / Random next wallpaper |
| `SUPER + SHIFT + N` / `SHIFT + V` | Wi-Fi TUI / VPN Manager TUI |
| `SUPER + SHIFT + B` | Battery & Performance Studio |
| `SUPER + ALT + N` / `ALT + D` | Night Light (`4500K`) / Do Not Disturb toggle |
| `SUPER + SHIFT + C` | Screen pixel color picker (`#HEX` copied) |
| `SUPER + ALT + V` / `ALT + C` | Clipboard history (`clip-menu`) / `cava` visualizer |
| `SUPER + SHIFT + P` / `ALT + P` / `Print` | Screenshot area / annotate (`satty`) |
| `SUPER + /` or `SUPER + F1` | 5-page Shortcuts Cheatsheet |
| `SUPER + L` / `SUPER + X` | Lock screen (`hyprlock`) / Power menu |
| `SUPER + C` / `V` / `F` / `P` | Close / Float / Fullscreen / Pseudo-tile |
| `SUPER + 1..0` / `SHIFT + 1..0` | Switch / Move window to workspace `1..10` |
| `SUPER + S` / `SHIFT + S` / `ALT + M` | Scratchpad toggle / move / music scratchpad |

---

## Hardware & System Tuning (`system/`)

Tuned specifically for **Intel Comet Lake + NVIDIA Turing (`Quadro T1000`)** hybrid laptops on Arch Linux:
- **Hybrid GPU Power Management (`system/etc/modprobe.d/nvidia-pm.conf`)**: Enables `NVreg_DynamicPowerManagement=0x02` so the discrete NVIDIA GPU enters RTD3 `D3cold` (`suspended`) automatically when idle, while `prime-run <cmd>` or `gamemoderun %command%` offloads heavy workloads on demand.
- **Battery & Thermal Tuning (`system/etc/tlp.d/01-precision-battery.conf`)**: Quiet ACPI platform profile, `balance_power` / `power` EPP, PCIe ASPM powersave, runtime PM, USB autosuspend, and `turbo off` on battery.
- **Reliable Sleep (`system/etc/systemd/sleep.conf.d/10-s2idle.conf` + `system/scripts/fix-sleep`)**: Enforces `s2idle` rather than ACPI `deep` (S3), because Dell Precision 5550 / XPS 9500 firmware hangs on S3 resume with a black screen and lit keyboard.
- **ZRAM & Responsive Memory (`system/etc/sysctl.d/99-zram.conf`)**: `vm.swappiness = 180`, `vm.page-cluster = 0`, tuned watermarks for compressed ZRAM swap.
- **Quiet Boot & Ly Display Manager (`system/scripts/fix-boot-and-ly`, `finish-rice-system`)**: Kernel `printk = 3 3 3 3`, `ter-v32n` 4K console font, `systemd-boot` `console-mode 0`, Tokyo Night `ly` on `tty1`, and OEM `bgrt` Plymouth splash.

---

## Wallpapers (`wallpapers/`)

12 curated 4K/5K Tokyo Night & Neon City backgrounds ready for `awww` and `hyprlock`:
- `arch-minimal-4k.png`, `stripes-minimal-4k.png`
- `astronaut-flying-5k.png`, `synthwave-bike-4k.png`
- `neon-city-5k.png`, `neon-city-harbor.jpg`, `neon-city-metro.jpg`, `neon-city-rooftop.jpg`, `neon-city-shrine.jpg`
- `tokyo-night-alley.jpg`, `tokyo-night-fuji.jpg`, `tokyo-night-lake.jpg`

---

## Installation

> **Important:** Review hardware-specific files in `config/hypr/monitors.conf`, `config/hypr/workspaces.conf`, and `system/` before applying on a different machine.

```bash
git clone https://github.com/Aspekt12/my-arch-rice.git
cd my-arch-rice

# 1. Install user configs, scripts, dotfiles, and wallpapers (backs up existing files)
./install.sh --dotfiles

# 2. (Optional) Install all Arch & AUR packages
./install.sh --packages

# 3. (Optional, Dell Precision 5550 / Intel+NVIDIA) Install /etc tuning drop-ins
./install.sh --system
```

### Extra Binaries & Personal Setup Notes
- **YouTube Music TUI (`cliamp`)**: Place the `cliamp` binary and JS runtime (`bun`) in `~/.local/bin/`, then update `cookies_from` in `~/.config/cliamp/config.toml` to point to your signed-in Zen/Firefox/Brave profile (or run `cliamp setup`).
- **System Control Center (`settings-tui`)**: Place the `settings-tui` binary in `~/.local/bin/` for option `[1]` in the Settings Hub (`SUPER + I`).
- **VPN configs**: Drop your own WireGuard (`.conf`) or OpenVPN (`.ovpn`) profiles into `~/.config/vpn/` (excluded from this repo for security).
- **Display & Workspace bindings**: Adjust `nwg-displays` or `~/.local/bin/hypr-monitors` after installation to match your panel descriptions.
