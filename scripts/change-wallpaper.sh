#!/usr/bin/env bash

img=$(find "$HOME/Pictures/Wallpapers" -type f | shuf -n 1)
for monitor in $(hyprctl monitors | awk '/^Monitor / {print $2}'); do
  hyprctl hyprpaper wallpaper "$monitor,$img"
done

