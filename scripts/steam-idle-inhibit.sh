#!/usr/bin/env bash
# Suppress the screen lock/idle timeout while a Steam game is running.
#
# Steam wraps every game it launches (including non-Steam games added to
# the library) in a "reaper SteamLaunch ..." watchdog process, so polling
# for that is a reliable game-is-running signal without needing gamemoded.
#
# Toggles caelestia-shell's idleInhibitor IPC target on state transitions.

poll_interval=5
was_running=0

while true; do
  if pgrep -f "SteamLaunch" >/dev/null 2>&1; then
    is_running=1
  else
    is_running=0
  fi

  if [[ "$is_running" != "$was_running" ]]; then
    if [[ "$is_running" == 1 ]]; then
      caelestia-shell ipc call idleInhibitor enable >/dev/null 2>&1
    else
      caelestia-shell ipc call idleInhibitor disable >/dev/null 2>&1
    fi
    was_running=$is_running
  fi

  sleep "$poll_interval"
done
