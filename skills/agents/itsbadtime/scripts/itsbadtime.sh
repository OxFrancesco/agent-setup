#!/bin/bash
# itsbadtime.sh        bedtime: save the keyboard light level, mute every audio
#                      output, turn the keyboard backlight off, blank all screens.
# itsbadtime.sh wake   morning: screens on, every audio output unmuted, keyboard
#                      backlight back to its bedtime level.
# The PC stays on either way. ITSBADTIME_DRY=1 checks without changing anything.

mode=${1:-sleep}
dry=${ITSBADTIME_DRY:-}
run() { if [[ -n $dry ]]; then echo "would run: $*"; else "$@"; fi; }
state=${XDG_STATE_HOME:-$HOME/.local/state}/itsbadtime/state

# A systemd timer may start without Hyprland's socket name, and old sessions
# leave stale folders behind: use the first one Hyprland answers on.
if ! hyprctl monitors >/dev/null 2>&1; then
  for dir in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/hypr/*/; do
    export HYPRLAND_INSTANCE_SIGNATURE=$(basename "$dir")
    hyprctl monitors >/dev/null 2>&1 && break
  done
fi

sinks() { pactl list sinks short | awk '{print $2}'; }

if [[ $mode == wake ]]; then
  hyprctl monitors >/dev/null || { echo "Hyprland not reachable" >&2; exit 1; }
  run hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'

  for sink in $(sinks); do run pactl set-sink-mute "$sink" 0; done

  # Keyboard light goes back to its bedtime level, or full if it was already off.
  level=$(awk '$1 == "kbd" {print $2}' "$state" 2>/dev/null)
  [[ -z $level || $level == 0 ]] && level=100%
  run brightnessctl -q -d kbd_backlight set "$level"
  exit 0
fi

# Bedtime. Save the keyboard level for the morning, unless the screens are
# already off (a second run would save 0 over the real level).
if [[ -z $dry ]] && hyprctl monitors -j | grep -q '"dpmsStatus": true'; then
  mkdir -p "$(dirname "$state")"
  {
    echo "kbd $(brightnessctl -d kbd_backlight g)"
  } > "$state"
fi

for sink in $(sinks); do
  run pactl set-sink-mute "$sink" 1
done

run brightnessctl -q -d kbd_backlight set 0

hyprctl monitors >/dev/null || { echo "Hyprland not reachable" >&2; exit 1; }
run hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
