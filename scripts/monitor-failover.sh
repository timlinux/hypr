#!/usr/bin/env bash
# Surface apps from the external monitor on the laptop panel the moment it's
# unplugged, instead of leaving them on a hidden background workspace that
# has to be hunted down manually.
#
# Hyprland already migrates a disconnected monitor's workspaces onto
# whatever monitor is left, but doesn't switch focus there — so the windows
# are alive but invisible until you flip to workspace 11-20 yourself. It
# also doesn't reclaim them back onto DP-9 when it reconnects (workspace
# rules only apply at creation, not continuously). Both ends of the hotplug
# need an explicit nudge.
#
# This build's hyprctl requires Lua-expression dispatch syntax
# (hl.dsp.xxx({...})) rather than the classic "dispatch DISPATCHER ARGS"
# form — confirmed by hand against this Hyprland 0.57.1 instance, whose
# `dispatch` CLI command now evals its argument as Lua.

external_monitor="DP-9"
internal_monitor="eDP-1"
external_workspaces=(11 12 13 14 15 16 17 18 19 20)
default_external_workspace=11

last_external_ws="$default_external_workspace"
last_internal_ws=1

socket_path="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

socat -u UNIX-CONNECT:"$socket_path" - | while IFS= read -r line; do
  event="${line%%>>*}"
  data="${line#*>>}"

  case "$event" in
  focusedmon)
    IFS=',' read -r mon ws <<<"$data"
    case "$mon" in
    "$external_monitor") last_external_ws="$ws" ;;
    "$internal_monitor") last_internal_ws="$ws" ;;
    esac
    ;;
  monitorremoved)
    if [[ "$data" == "$external_monitor" ]]; then
      # Give Hyprland's own migration a moment to land the workspace on
      # eDP-1 before switching focus to it.
      sleep 0.3
      hyprctl dispatch "hl.dsp.focus({workspace = \"$last_external_ws\"})" >/dev/null 2>&1
    fi
    ;;
  monitoraddedv2)
    IFS=',' read -r _id name _desc <<<"$data"
    if [[ "$name" == "$external_monitor" ]]; then
      for ws in "${external_workspaces[@]}"; do
        hyprctl dispatch "hl.dsp.workspace.move({workspace = \"$ws\", monitor = \"$external_monitor\"})" >/dev/null 2>&1
      done
      hyprctl dispatch "hl.dsp.focus({workspace = \"$last_internal_ws\"})" >/dev/null 2>&1
    fi
    ;;
  esac
done
