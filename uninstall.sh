#!/usr/bin/env bash
set -euo pipefail

APPLET_ID="com.pomodoro.timer"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 was not found." >&2
    exit 1
fi

kpackagetool6 -t Plasma/Applet -r "$APPLET_ID"
echo "Removed $APPLET_ID."
