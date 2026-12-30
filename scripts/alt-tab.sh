#!/usr/bin/env bash
# Cycle through open windows in most-recently-used order — scope "workspace"
# stays on the current workspace, scope "all" spans every workspace (Hyprland's
# built-in cyclenext dispatcher only ever does the former). meta+Tab =
# workspace-scoped forward, alt+Tab = all-workspace forward; +Shift = backward.
#
# Repeated taps within session_timeout_ms continue stepping through the
# same frozen MRU snapshot (like holding Alt and tapping Tab on
# macOS/Windows); a pause longer than that starts a fresh snapshot from
# whatever is focused when you next press it.
#
# Usage: alt-tab.sh <next|prev> <workspace|all>
#
# Parses hyprctl's plain-text output with awk/grep rather than piping -j
# JSON through python3/jq: neither is on the PATH that Hyprland's own
# exec_cmd dispatcher gives this script (confirmed by hand — both resolve
# fine in an interactive shell, which is a different, richer PATH), so a
# python3-based version of this script silently did nothing when run from
# a keybind despite working when run directly from a terminal.
#
# This build's hyprctl requires Lua-expression dispatch syntax
# (hl.dsp.xxx({...})) rather than the classic "dispatch DISPATCHER ARGS"
# form — confirmed by hand against this Hyprland 0.57.1 instance, whose
# `dispatch` CLI command now evals its argument as Lua.

direction=${1:-next}
scope=${2:-all}
session_timeout_ms=1500

# Namespaced per scope so a meta+Tab (workspace) session and an alt+Tab
# (all) session never share/clobber each other's snapshot or index.
state_dir="$XDG_RUNTIME_DIR/hypr-alt-tab/$scope"
mkdir -p "$state_dir"
list_file="$state_dir/list"
index_file="$state_dir/index"
stamp_file="$state_dir/stamp"

now=$(date +%s%3N)
last=$(cat "$stamp_file" 2>/dev/null || echo 0)
echo "$now" >"$stamp_file"

if ((now - last > session_timeout_ms)) || [[ ! -s "$list_file" ]]; then
  # Each client's "Window <addr> -> ..." header (no 0x prefix) is followed
  # by its indented fields; collect workspace id + focusHistoryID per
  # window, emitting one "focusHistoryID workspace 0xaddr" line per window
  # at the next "Window " header (or at EOF for the last one).
  windows=$(hyprctl clients | awk '
    /^Window / { if (addr != "") print fh, ws, "0x" addr; addr = $2; ws = ""; fh = "" }
    /^\tworkspace:/ { ws = $2 }
    /^\tfocusHistoryID:/ { fh = $2 }
    END { if (addr != "") print fh, ws, "0x" addr }
  ')
  if [[ "$scope" == "workspace" ]]; then
    current_ws=$(hyprctl activeworkspace | awk 'NR==1 { print $2 }')
    windows=$(echo "$windows" | awk -v ws="$current_ws" '$2 == ws')
  fi
  echo "$windows" | sort -n | awk 'NF { print $3 }' >"$list_file"
  echo 0 >"$index_file"
fi

mapfile -t addresses <"$list_file"
count=${#addresses[@]}
((count < 2)) && exit 0

index=$(cat "$index_file" 2>/dev/null || echo 0)
if [[ "$direction" == "prev" ]]; then
  index=$(((index - 1 + count) % count))
else
  index=$(((index + 1) % count))
fi
echo "$index" >"$index_file"

hyprctl dispatch "hl.dsp.focus({window = \"address:${addresses[$index]}\"})" >/dev/null 2>&1
