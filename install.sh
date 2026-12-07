#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPLET_ID="com.pomodoro.timer"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 was not found. Please install KDE Plasma 6 / KPackage tools." >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -s "$APPLET_ID" >/dev/null 2>&1; then
    echo "Upgrading existing $APPLET_ID widget..."
    kpackagetool6 -t Plasma/Applet -u "$SCRIPT_DIR"
else
    echo "Installing $APPLET_ID widget..."
    kpackagetool6 -t Plasma/Applet -i "$SCRIPT_DIR"
fi

echo
echo "Done! To add the widget:"
echo "  1. Right-click your KDE panel or desktop -> 'Add or Manage Widgets...'"
echo "  2. Search for 'Pomodoro Timer' and add it."
echo
echo "Or test it standalone with:"
echo "  plasmawindowed $APPLET_ID"
