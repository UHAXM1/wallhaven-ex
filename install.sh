#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ID="org.uhax.wallhavenex"
SERVICE_NAME="wallhavenex-dbus.service"
LEGACY_SERVICE_NAME="wallhaven-dbus.service"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/wallpapers/$PLUGIN_ID"
SYSTEMD_USER_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
SERVICE_FILE="$SYSTEMD_USER_DIR/$SERVICE_NAME"
LEGACY_SERVICE_FILE="$SYSTEMD_USER_DIR/$LEGACY_SERVICE_NAME"

NO_RESTART=false
UNINSTALL=false

usage() {
    cat <<EOF
Wallhaven Ex ($PLUGIN_ID) installer

Usage:
  ./install.sh [options]

Options:
  --no-restart   Install plugin and D-Bus service without restarting Plasma
  --uninstall    Stop/disable the D-Bus service and remove the installed plugin
  -h, --help     Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --no-restart) NO_RESTART=true ;;
        --uninstall)  UNINSTALL=true ;;
        -h|--help)    usage; exit 0 ;;
        *)
            echo "Unknown option: $arg" >&2
            usage >&2
            exit 1
            ;;
    esac
done

restart_plasma() {
    if [[ "$NO_RESTART" == true ]]; then
        echo "Skipping Plasma restart (--no-restart)."
        return
    fi
    if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet plasma-plasmashell.service; then
        echo "Restarting Plasma Shell..."
        systemctl --user restart plasma-plasmashell.service
    else
        echo "Note: Restart Plasma manually to reload plugins:"
        echo "  systemctl --user restart plasma-plasmashell.service"
        echo "  # or: kquitapp6 plasmashell && kstart plasmashell"
    fi
}

if [[ "$UNINSTALL" == true ]]; then
    echo "Uninstalling Wallhaven Ex ($PLUGIN_ID)..."
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user disable --now "$SERVICE_NAME" 2>/dev/null || true
    fi
    if [[ -f "$SERVICE_FILE" ]]; then
        rm -f "$SERVICE_FILE"
        echo "Removed $SERVICE_FILE"
        if command -v systemctl >/dev/null 2>&1; then
            systemctl --user daemon-reload || true
        fi
    fi
    if [[ -d "$INSTALL_DIR" ]]; then
        RESOLVED_INSTALL="$(cd -- "$INSTALL_DIR" && pwd -P)"
        if [[ "$SCRIPT_DIR" == "$RESOLVED_INSTALL" ]]; then
            echo "Note: Script is running from inside $INSTALL_DIR; remove it manually:"
            echo "  rm -rf \"$INSTALL_DIR\""
        else
            rm -rf "$INSTALL_DIR"
            echo "Removed $INSTALL_DIR"
        fi
    fi
    restart_plasma
    echo "Done."
    exit 0
fi

echo "Installing Wallhaven Ex ($PLUGIN_ID)..."

# 1. Check Python D-Bus helper dependencies (warn only; plugin itself still installs)
if ! command -v python3 >/dev/null 2>&1; then
    echo "Warning: python3 not found. The D-Bus helper service requires python3, dbus, and gi." >&2
elif ! python3 -c "import dbus, gi" 2>/dev/null; then
    echo "Warning: Python D-Bus bindings (dbus / gi) are missing." >&2
    echo "Install them for full functionality:" >&2
    echo "  Arch/CachyOS:  sudo pacman -S python-dbus python-gobject" >&2
    echo "  Debian/Ubuntu: sudo apt install python3-dbus python3-gi" >&2
    echo "  Fedora:        sudo dnf install python3-dbus python3-gobject" >&2
fi

# 2. Install/update plugin files in ~/.local/share/plasma/wallpapers/org.uhax.wallhavenex
mkdir -p "$(dirname -- "$INSTALL_DIR")"
RESOLVED_INSTALL=""
if [[ -d "$INSTALL_DIR" ]]; then
    RESOLVED_INSTALL="$(cd -- "$INSTALL_DIR" && pwd -P)"
fi

if [[ "$SCRIPT_DIR" == "$RESOLVED_INSTALL" ]]; then
    echo "Already running from $INSTALL_DIR; skipping file copy."
else
    echo "Copying plugin files to $INSTALL_DIR..."
    if command -v rsync >/dev/null 2>&1; then
        mkdir -p "$INSTALL_DIR"
        rsync -a --delete \
            --exclude '.git' \
            --exclude '__pycache__' \
            --exclude '*.pyc' \
            --exclude 'GEMINI.md' \
            "$SCRIPT_DIR/" "$INSTALL_DIR/"
    else
        rm -rf "$INSTALL_DIR"
        mkdir -p "$INSTALL_DIR"
        (
            cd -- "$SCRIPT_DIR"
            tar --exclude='.git' --exclude='__pycache__' --exclude='*.pyc' --exclude='GEMINI.md' -cf - .
        ) | (
            cd -- "$INSTALL_DIR"
            tar -xf -
        )
    fi
fi

# 3. Make D-Bus helper executable and install systemd user unit
HELPER_SCRIPT="$INSTALL_DIR/tools/wallhaven-dbus.py"
SERVICE_TEMPLATE="$INSTALL_DIR/tools/wallhavenex-dbus.service.in"

if [[ ! -f "$HELPER_SCRIPT" ]]; then
    echo "Error: Expected helper script not found at $HELPER_SCRIPT" >&2
    exit 1
fi
chmod +x "$HELPER_SCRIPT"

mkdir -p "$SYSTEMD_USER_DIR"
# Clean up legacy wallhaven-dbus.service if migrating from <= 4.0
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user disable --now "$LEGACY_SERVICE_NAME" 2>/dev/null || true
fi
if [[ -f "$LEGACY_SERVICE_FILE" ]]; then
    rm -f "$LEGACY_SERVICE_FILE"
    echo "Removed legacy systemd user service: $LEGACY_SERVICE_FILE"
fi

shopt -u patsub_replacement 2>/dev/null || true
if [[ -f "$SERVICE_TEMPLATE" ]]; then
    service_content="$(tr -d '\r' < "$SERVICE_TEMPLATE")"
    service_content="${service_content//@INSTALL_DIR@\/tools\/wallhaven-dbus.py/\"$HELPER_SCRIPT\"}"
    service_content="${service_content//@INSTALL_DIR@/$INSTALL_DIR}"
    printf '%s\n' "$service_content" > "$SERVICE_FILE"
else
    cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=Wallhaven Ex wallpaper D-Bus control service
After=graphical-session.target dbus.socket
Wants=dbus.socket

[Service]
Type=dbus
BusName=org.uhax.wallhavenex
ExecStart=/usr/bin/python3 "$HELPER_SCRIPT"
Restart=on-failure
Environment=WALLHAVEN_SYNC_GROUP=default

[Install]
WantedBy=default.target
EOF
fi
echo "Installed systemd user service: $SERVICE_FILE"

# 4. Reload systemd and enable/restart the D-Bus service
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload
    systemctl --user enable "$SERVICE_NAME"
    if systemctl --user restart "$SERVICE_NAME"; then
        echo "D-Bus service $SERVICE_NAME is active and running."
    else
        echo "Warning: Failed to start $SERVICE_NAME. Check: systemctl --user status $SERVICE_NAME" >&2
    fi
else
    echo "Warning: systemctl not found; start $HELPER_SCRIPT manually in your session." >&2
fi

# 5. Reload Plasma Shell
restart_plasma

echo
echo "Installation complete!"
echo "Right-click the desktop -> Configure Desktop and Wallpaper -> Wallpaper type: Wallhaven Ex -> Apply."
