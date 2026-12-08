#!/usr/bin/env sh
ACTION="$1"
MARK="scratch-$2"

WIDTH="60%"
HEIGHT="70%"

center_floating_pane() {
  # niri msg action move-window-to-floating
  niri msg action set-window-width "$WIDTH"
  niri msg action set-window-height "$HEIGHT"
  sleep 0.1
  niri msg action center-window
}

case "$ACTION" in
  toggle)
    if nirius list-marked "$MARK" | grep -q .; then
      if nirius focus --marked "$MARK" --focused-workspace; then
        # This slot is already open on screen -> hide it
        nirius scratchpad-show --marked "$MARK"
      else
        # Bring this slot up (without resizing/re-centering);
        # if another slot was open, the 1st call hides it and the 2nd brings this one up
        nirius scratchpad-show --marked "$MARK"
        if ! nirius focus --marked "$MARK" --focused-workspace; then
          nirius scratchpad-show --marked "$MARK"
          nirius focus --marked "$MARK" --focused-workspace
        fi
      fi
    else
      # First time tagging into this slot: size/center once, mark it, and hide it
      center_floating_pane
      nirius toggle-mark "$MARK"
      nirius scratchpad-toggle
    fi
    ;;

  remove)
    if nirius list-marked "$MARK" | grep -q .; then
      if ! nirius focus --marked "$MARK" --focused-workspace; then
        nirius scratchpad-show --marked "$MARK"
        nirius focus --marked "$MARK" --focused-workspace || nirius scratchpad-show --marked "$MARK"
      fi

      nirius toggle-mark "$MARK"
      nirius scratchpad-toggle --no-move
      niri msg action move-window-to-tiling
    fi
    ;;
esac