# Wallhaven Ex (v4.0)

An unofficial KDE Plasma 6 wallpaper plugin for [wallhaven.cc](https://wallhaven.cc) with search, collections, favorites, local folders, slideshow controls, transitions/effects, disk caching, KWallet API key storage, lock-screen sync, and customizable desktop context menu actions.

## Attribution & Port Notice

**Wallhaven Ex v4.0** is maintained and ported by **UHAX**, based on the original [Wallhaven Plasma 6 Plugin](https://github.com/doodersrage/wallhaven-plasma-6-plugin) (`v3.7.1`) created by **Robert McDowell**.

Licensed under **GPL-2.0-or-later**.

---

## What's New in Version 4.0

- **Plugin Port & Rebranding (`org.uhax.wallhaven`)**
  - Updated plugin ID to `org.uhax.wallhaven` and display name to **Wallhaven Ex** in `metadata.json` so the package registers cleanly in KDE Plasma 6 wallpaper settings without colliding with upstream installs.
  - Bumped plugin version to **4.0**.
- **New "Context Menu" Settings Tab**
  - Added a dedicated **Context Menu** tab under **Configure Desktop and Wallpaper → Show: All settings**.
  - Added individual on/off checkboxes for all 13 desktop right-click actions:
    - **Desktop Right-Click Actions (enabled by default):** *Reload Wallpaper*, *Next Wallpaper*, *Previous Wallpaper*, *Pause / Resume Slideshow*, *Favorite on Wallhaven*, *Block This Wallpaper*, *Open in Browser*, and *Save Wallpaper*.
    - **Additional Actions (disabled by default, opt-in):** *Similar Wallpapers*, *Wallpaper Info*, *Copy Wallpaper ID*, *Copy Tags*, and *Copy Page URL*.
- **Wallpaper Info Dialog Fixes (`DetailsSheet.qml` & `main.qml`)**
  - Converted the Wallpaper Info popup from an inline wallpaper-layer overlay (which sat behind Plasma's desktop containment and could not receive clicks) into a real top-level `Window` (`Qt.Dialog`).
  - Fixed the **Close** button, titlebar close button, and `Esc` shortcut so the dialog closes reliably and can be reopened cleanly.
  - Replaced the static text label with a read-only `TextArea` so wallpaper details (ID, resolution, tags, URL, etc.) can be highlighted and copied with the mouse, `Ctrl+C`, or right-click.
  - Populated fallback details text when full metadata hasn't loaded yet, removed the stuck non-auto-hiding desktop status banner, and ensured clicking **Wallpaper Info** raises/activates the window if it is already open.
- **Settings Panel Tab Scrolling & Padding Fix (`config.qml`)**
  - Added bottom scroll padding across all 7 settings tabs (`Wallpapers`, `Filters`, `Slideshow`, `Desktop`, `Storage`, `Maintenance`, `Context Menu`) and fixed outer container sizing so options near the bottom of each tab are no longer hidden behind Plasma's Apply button bar.
- **Helper Installer (`install.sh`)**
  - Added an `install.sh` helper script (with `--no-restart` and `--uninstall` options) to install the plugin, configure and start `wallhaven-dbus.service`, and restart Plasma Shell, with safe path quoting for custom `$XDG_DATA_HOME` paths.
- **Additional Bug Fixes**
  - **Qt 6 `StandardPaths` URL handling (`main.qml`)**: Fixed malformed `file://file:///` URLs in the Save Wallpaper dialog and local fallback preview capture (`previewCacheFile`).
  - **Attribution auto-hide (`AttributionBanner.qml`)**: Fixed `AttributionAutoHideSec` permanently hiding the attribution overlay after the first wallpaper by replacing imperative `visible = false` with an `autoHidden` state property that resets on each new wallpaper.
  - **On-demand `Copy Tags` (`main.qml`)**: Enabled the `Copy Tags` context menu action whenever a wallpaper is loaded so tags can be fetched on demand even with attribution off and no API key.
  - **Day/Night-only slideshow pause (`main.qml`, `config.qml`)**: Fixed the Pause checkbox and resume logic so slideshows using only Day/Night intervals (with base interval `0`) can be paused and resumed properly.
  - **Settings export/import & search filter (`wallhaven.js`, `config.qml`)**: Added all 13 `ContextMenu*` keys to `EXPORTABLE_SETTINGS_KEYS` and added matching keywords to the settings filter bar.
  - **D-Bus helper fixes (`tools/wallhaven-dbus.py`)**: Fixed CLI argument parsing for `warm <count>` and `copysearch <query>`, fixed local folder browsing on symlinked `$HOME` directories (e.g., `/home` → `/var/home`), and synced `GetPluginVersion()` to `4.0`.

---

## Requirements

- KDE Plasma **6.2** or newer (`X-Plasma-API-Minimum-Version: 6.2`)
- Python 3 with D-Bus and GObject Introspection bindings (for the background D-Bus helper service):
  - **Arch Linux / CachyOS / EndeavourOS:** `sudo pacman -S python-dbus python-gobject`
  - **Debian / Ubuntu / KDE Neon:** `sudo apt install python3-dbus python3-gi`
  - **Fedora:** `sudo dnf install python3-dbus python3-gobject`
- Optional: `curl` (for downloading original-resolution cached files), `kwallet-query` (for KWallet API key storage), and `realesrgan-ncnn-vulkan` (for low-res AI upscaling).

---

## Installation

### Option 1: Helper Script (Recommended)

Clone the repository and run the bundled `install.sh` helper script:

```bash
git clone https://github.com/UHAXM1/wallhaven-ex.git
cd wallhaven-ex
./install.sh
```

The script automatically:
- Installs (or updates) the plugin into `~/.local/share/plasma/wallpapers/org.uhax.wallhaven`
- Marks `tools/wallhaven-dbus.py` as executable
- Generates and installs `~/.config/systemd/user/wallhaven-dbus.service`
- Reloads systemd, enables/starts `wallhaven-dbus.service`, and restarts Plasma Shell

Optional flags:
- `./install.sh --no-restart` — install/update without restarting Plasma Shell
- `./install.sh --uninstall` — stop/disable the D-Bus service and remove the installed plugin

Then right-click the desktop → **Configure Desktop and Wallpaper** → set **Wallpaper type** to **Wallhaven Ex** → click **Apply**.

---

### Option 2: Manual Installation (Fallback)

If you prefer to install manually (or your system does not use `systemd` user services):

1. Copy or place the repository folder into your local Plasma wallpapers directory as `org.uhax.wallhaven`:
   ```bash
   git clone https://github.com/UHAXM1/wallhaven-ex.git ~/.local/share/plasma/wallpapers/org.uhax.wallhaven
   ```
2. Set up the background D-Bus service (see below).
3. Restart Plasma Shell so it picks up the plugin and config schema:
   ```bash
   systemctl --user restart plasma-plasmashell.service
   ```
   *(If your session does not use systemd for Plasma, run `kquitapp6 plasmashell && kstart plasmashell`.)*
4. Right-click the desktop → **Configure Desktop and Wallpaper** → set **Wallpaper type** to **Wallhaven Ex** → click **Apply**.

#### Manual Background D-Bus Service Setup (`wallhaven-dbus.service`)

Because Plasma QML wallpaper items cannot directly access arbitrary files, KWallet, lock-screen settings, or external tools, the plugin relies on the bundled Python session D-Bus helper (`tools/wallhaven-dbus.py`, bus name `org.robertsm.Wallhaven`).

1. Make sure the helper script is executable:
   ```bash
   chmod +x ~/.local/share/plasma/wallpapers/org.uhax.wallhaven/tools/wallhaven-dbus.py
   ```
2. Create the systemd user service directory if it does not already exist:
   ```bash
   mkdir -p ~/.config/systemd/user
   ```
3. Create `~/.config/systemd/user/wallhaven-dbus.service` with the following contents:
   ```ini
   [Unit]
   Description=Wallhaven wallpaper D-Bus control service
   After=graphical-session.target dbus.socket
   Wants=dbus.socket

   [Service]
   Type=dbus
   BusName=org.robertsm.Wallhaven
   ExecStart=/usr/bin/python3 %h/.local/share/plasma/wallpapers/org.uhax.wallhaven/tools/wallhaven-dbus.py
   Restart=on-failure
   Environment=WALLHAVEN_SYNC_GROUP=default

   [Install]
   WantedBy=default.target
   ```
4. Reload systemd, enable the service on login, and start it now:
   ```bash
   systemctl --user daemon-reload
   systemctl --user enable --now wallhaven-dbus.service
   ```
5. Verify that the service is active and running:
   ```bash
   systemctl --user status wallhaven-dbus.service
   ```

Once running, the warning banner in **Configure Desktop and Wallpaper** will clear and features such as KWallet API key storage, disk cache management, local folder playlists, lock-screen sync, Variety integration, and multi-monitor sync will be available.

---

## Customizing the Desktop Right-Click Menu

1. Right-click the desktop → **Configure Desktop and Wallpaper**.
2. Set **Show** to **All settings**.
3. Open the **Context Menu** tab.
4. Toggle any of the default or additional actions on or off and click **Apply**.
