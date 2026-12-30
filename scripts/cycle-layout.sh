#!/usr/bin/env bash
# Cycle through layouts on the current workspace

layouts=("master" "dwindle" "scrolling" "monocle")

# Get current layout
current=$(hyprctl activeworkspace -j | grep -oP '"tiledLayout":\s*"\K[^"]+')

# Find current index and get next
current_idx=0
for i in "${!layouts[@]}"; do
  if [[ "${layouts[$i]}" == "$current" ]]; then
    current_idx=$i
    break
  fi
done

next_idx=$(((current_idx + 1) % ${#layouts[@]}))
next_layout="${layouts[$next_idx]}"

# Get current workspace ID
ws_id=$(hyprctl activeworkspace -j | grep -oP '"id":\s*\K[0-9]+' | head -1)

# Set the layout for this workspace
hyprctl keyword workspace "$ws_id, layout:$next_layout"

# Notify user
hyprctl notify 1 2000 "rgb(8dcdff)" "Layout: $next_layout"
