# Emacs-style navigation with editor-like selection support.
# Ctrl-arrow bindings restore the navigation shortcuts from zsh_old; Alt chords
# remain available as aliases. Tmux uses Alt-arrow for pane navigation.
zle_highlight=(region:bg=blue)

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
  eval "function ${_move}-select() { _start_selection; zle .${_move} }"
  eval "function ${_move}-clear() { _clear_selection; zle .${_move} }"
  zle -N "${_move}-select"
  zle -N "${_move}-clear"
done
unset _move

# Preserve autosuggestion acceptance for the cursor-motion widgets wrapped above.
# The plugin rebinds widgets at each prompt, so register these before then.
if (( $+widgets[autosuggest-accept] )); then
  typeset -ga ZSH_AUTOSUGGEST_ACCEPT_WIDGETS
  typeset -ga ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS
  typeset -ga ZSH_AUTOSUGGEST_IGNORE_WIDGETS
  ZSH_AUTOSUGGEST_ACCEPT_WIDGETS+=(forward-char-clear end-of-line-clear)
  ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS+=(forward-word-clear)
  ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(fzf-history-widget)
fi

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

# Ctrl+Left/Right move by word; Ctrl+Up/Down move to command boundaries.
# Keep Alt variants as aliases for terminals or multiplexers that prefer them.
bindkey '^[[1;5C' forward-word-clear
bindkey '^[[1;5D' backward-word-clear
bindkey '^[[1;5A' beginning-of-line-clear
bindkey '^[[1;5B' end-of-line-clear
bindkey '^[[1;3C' forward-word-clear
bindkey '^[[1;3D' backward-word-clear
bindkey '^[[1;3A' beginning-of-line-clear
bindkey '^[[1;3B' end-of-line-clear
bindkey '^[f' forward-word-clear
bindkey '^[b' backward-word-clear

# Ctrl+Shift+arrows select by word or to the command boundary.
bindkey '^[[1;6C' forward-word-select
bindkey '^[[1;6D' backward-word-select
bindkey '^[[1;6A' beginning-of-line-select
bindkey '^[[1;6B' end-of-line-select
# Alt+Shift aliases.
bindkey '^[[1;4C' forward-word-select
bindkey '^[[1;4D' backward-word-select
bindkey '^[[1;4A' beginning-of-line-select
bindkey '^[[1;4B' end-of-line-select

# Ctrl+Backspace / Ctrl+Delete remove a word; unmodified keys handle characters.
bindkey '^?' smart-backspace
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word
# Alt word-deletion aliases and terminal-specific CSI-u variants.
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

# PageUp/PageDown jump to the start/end of the history buffer.
bindkey '^[[5~' beginning-of-buffer-or-history
bindkey '^[[6~' end-of-buffer-or-history

# Keep Ctrl-R on fzf history search after all plugins and custom widgets load.
if (( $+widgets[fzf-history-widget] )); then
  bindkey -M emacs '^R' fzf-history-widget
fi
