# Completion styles. fzf-tab uses the fzf menu when available; otherwise use
# Zsh's native selectable menu.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' completer _complete _ignored
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:complete:*:options' sort false

if (( $+commands[fzf] )); then
  zstyle ':completion:*' menu no
  zstyle ':fzf-tab:*' switch-group '<' '>'
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --icons=auto --color=auto --long $realpath'
    zstyle ':fzf-tab:complete:z:*' fzf-preview 'eza --icons=auto --color=auto --long $realpath'
  fi
else
  zstyle ':completion:*' menu select
fi
