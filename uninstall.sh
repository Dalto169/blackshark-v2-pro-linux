#!/bin/sh
# Removes SharkControl. Your saved profiles, look settings and EQ backup in
# ~/.config/sharkcontrol and ~/.local/share/sharkcontrol are kept unless
# you pass --purge. Nothing on the headset itself is changed.
set -e

BIN="$HOME/.local/bin"
RULE=/etc/udev/rules.d/70-razer-blackshark.rules

pkill -f "$BIN/sharkcontrol" 2>/dev/null || true
rm -f "$BIN/sharkcontrol" "$BIN/sharkcontrol-battery" \
      "$HOME/.local/share/applications/sharkcontrol.desktop" \
      "$HOME/.config/autostart/sharkcontrol.desktop"

if [ "$1" = "--purge" ]; then
    rm -rf "$HOME/.config/sharkcontrol" "$HOME/.local/share/sharkcontrol"
    echo "Removed saved profiles, settings and the EQ backup."
fi

if [ -f "$RULE" ]; then
    echo "Removing the udev rule (needs root)..."
    if [ -t 0 ] && command -v sudo >/dev/null; then SU=sudo; else SU=pkexec; fi
    $SU sh -c "rm -f \"$RULE\" && udevadm control --reload-rules"
fi
echo "Uninstalled."
