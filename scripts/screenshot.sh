#!/usr/bin/env bash
# Screenshot script for Hyprland with Satty annotation
# Usage: screenshot.sh [region|full|window]

MODE="${1:-region}"

case "$MODE" in
    region)
        grim -g "$(slurp)" - | satty -f -
        ;;
    full)
        grim - | satty -f -
        ;;
    window)
        # Get active window geometry from hyprctl
        WIN_INFO=$(hyprctl -j activewindow)
        X=$(echo "$WIN_INFO" | grep -oP '"x":\s*\K\d+' | head -1)
        Y=$(echo "$WIN_INFO" | grep -oP '"y":\s*\K\d+' | head -1)
        W=$(echo "$WIN_INFO" | grep -oP '"width":\s*\K\d+' | head -1)
        H=$(echo "$WIN_INFO" | grep -oP '"height":\s*\K\d+' | head -1)

        if [[ -n "$X" && -n "$Y" && -n "$W" && -n "$H" ]]; then
            grim -g "${X},${Y} ${W}x${H}" - | satty -f -
        else
            # Fallback to region selection
            grim -g "$(slurp)" - | satty -f -
        fi
        ;;
    *)
        echo "Usage: $0 [region|full|window]"
        exit 1
        ;;
esac
