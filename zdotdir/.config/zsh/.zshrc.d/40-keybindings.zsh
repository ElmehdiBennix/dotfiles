# Emacs-style navigation with editor-like selection support.
# Alt chords are used for word/line actions so tmux can keep Ctrl chords for panes.

_start_selection() {
  (( REGION_ACTIVE )) || zle set-mark-command
}

_clear_selection() {
  REGION_ACTIVE=0
}

# Register selection-extending and selection-clearing variants of ZLE motions.
for _move in \
  forward-char backward-char forward-word backward-word \
  beginning-of-line end-of-line \
  beginning-of-buffer-or-history end-of-buffer-or-history; do
  eval "function ${_move}-select() { _start_selection; zle ${_move} }"
  eval "function ${_move}-clear() { _clear_selection; zle ${_move} }"
  zle -N "${_move}-select"
  zle -N "${_move}-clear"
done
unset _move

# Delete an active selection as a unit; otherwise delete one character.
smart-delete() {
  if (( REGION_ACTIVE )); then zle kill-region; else zle delete-char; fi
}

smart-backspace() {
  if (( REGION_ACTIVE )); then zle kill-region; else zle backward-delete-char; fi
}

zle -N smart-delete
zle -N smart-backspace

# Arrow keys clear an existing selection; Shift extends it by character.
bindkey '^[[C' forward-char-clear
bindkey '^[OC' forward-char-clear
bindkey '^[[D' backward-char-clear
bindkey '^[OD' backward-char-clear
bindkey '^[[1;2C' forward-char-select
bindkey '^[[1;2D' backward-char-select

# Alt+Left/Right move by word; Alt+Up/Down move to command boundaries.
bindkey '^[[1;3C' forward-word-clear
bindkey '^[[1;3D' backward-word-clear
bindkey '^[[1;3A' beginning-of-line-clear
bindkey '^[[1;3B' end-of-line-clear
bindkey '^[f' forward-word-clear
bindkey '^[b' backward-word-clear

# Alt+Shift+arrows select by word or to the command boundary.
bindkey '^[[1;4C' forward-word-select
bindkey '^[[1;4D' backward-word-select
bindkey '^[[1;4A' beginning-of-line-select
bindkey '^[[1;4B' end-of-line-select

# Alt+Backspace / Alt+Delete remove a word; unmodified keys handle characters.
bindkey '^?' smart-backspace
bindkey '^[^?' backward-kill-word
bindkey '^[^H' backward-kill-word
bindkey '^[[127;3u' backward-kill-word
bindkey '^[[3~' smart-delete
bindkey '^[[3;3~' kill-word
bindkey '^[[3;3u' kill-word

# Up/down search history by the text already typed (provided by the plugin).
if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[OA' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OB' history-substring-search-down
fi
