#!/bin/sh
# Installs SharkControl for the current user.
# The only step that needs root is the udev rule that lets your login session
# talk to the headset dongle. No kernel driver or system package is installed.
set -e

if [ "$(id -u)" = 0 ]; then
    echo "Run this as your normal user, not with sudo. It asks for root itself when needed." >&2
    exit 1
fi

HERE=$(cd "$(dirname "$0")" && pwd)
BIN="$HOME/.local/bin"
RULE=/etc/udev/rules.d/70-razer-blackshark.rules

if ! python3 -c 'import PyQt6.QtWidgets, PyQt6.QtNetwork' 2>/dev/null; then
    cat >&2 <<'MSG'
PyQt6 is missing. Install it with your package manager, then run this again:
  Arch / CachyOS / Manjaro : sudo pacman -S python-pyqt6
  Fedora                   : sudo dnf install python3-pyqt6
  Debian / Ubuntu / Mint   : sudo apt install python3-pyqt6
  openSUSE                 : sudo zypper install python3-qt6
MSG
    exit 1
fi

mkdir -p "$BIN" "$HOME/.local/share/applications" "$HOME/.config/autostart"
install -m 755 "$HERE/sharkcontrol" "$BIN/sharkcontrol"
install -m 755 "$HERE/sharkcontrol-battery" "$BIN/sharkcontrol-battery"

desktop_entry() {
    cat <<DESK
[Desktop Entry]
Type=Application
Name=SharkControl
Comment=Razer BlackShark V2 Pro battery and settings
Exec=$BIN/sharkcontrol $1
Icon=audio-headset
Terminal=false
Categories=AudioVideo;Audio;Settings;HardwareSettings;
DESK
}
desktop_entry "" > "$HOME/.local/share/applications/sharkcontrol.desktop"
{
    desktop_entry "--tray"
    echo "X-KDE-autostart-after=panel"
    echo "X-GNOME-Autostart-enabled=true"
} > "$HOME/.config/autostart/sharkcontrol.desktop"

if ! cmp -s "$HERE/data/70-razer-blackshark.rules" "$RULE" 2>/dev/null; then
    echo "Installing the udev rule so your user can talk to the dongle (needs root)..."
    if [ -t 0 ] && command -v sudo >/dev/null; then SU=sudo; else SU=pkexec; fi
    $SU sh -c "install -m 644 \"$HERE/data/70-razer-blackshark.rules\" \"$RULE\" \
        && udevadm control --reload-rules && udevadm trigger --subsystem-match=hidraw"
fi

echo
echo "Done. Open 'SharkControl' from your app menu. It also starts in the tray when you log in."
echo "Quick battery check from a terminal: $BIN/sharkcontrol-battery"
