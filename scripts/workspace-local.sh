#!/usr/bin/env bash
# Translate a "local" workspace number (1-10) into the global workspace ID
# owned by whichever monitor currently has focus, then switch to it or move
# the active window to it. Keeps eDP-1's and DP-9's workspace numbering
# fully independent: eDP-1 owns IDs 1-10, DP-9 owns 11-20.
#
# Usage: workspace-local.sh <switch|move> <1-10>

mode=$1
n=$2

monitor=$(hyprctl activeworkspace -j | grep -oP '"monitor":\s*"\K[^"]+')
offset=0
[[ "$monitor" == "DP-9" ]] && offset=10

target=$((offset + n))

# This build's hyprctl requires Lua-expression dispatch syntax
# (hl.dsp.xxx({...})) rather than the classic "dispatch DISPATCHER ARGS"
# form — confirmed by hand against this Hyprland 0.57.1 instance, whose
# `dispatch` CLI command now evals its argument as Lua.
if [[ "$mode" == "move" ]]; then
  hyprctl dispatch "hl.dsp.window.move({workspace = \"$target\"})"
else
  hyprctl dispatch "hl.dsp.focus({workspace = \"$target\"})"
fi
