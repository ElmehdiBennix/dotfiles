# Sensible defaults that fall back cleanly when optional tools are absent.
if (( ! $+parameters[EDITOR] )); then
  if (( $+commands[nvim] )); then
    export EDITOR=nvim VISUAL=nvim
  elif (( $+commands[vim] )); then
    export EDITOR=vim VISUAL=vim
  else
    export EDITOR=vi VISUAL=vi
  fi
fi
export PAGER="${PAGER:-less}"

if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --group-directories-first --git'
  alias la='eza -lah --icons=auto --group-directories-first'
  alias tree='eza --tree --icons=auto'
fi

if (( $+commands[bat] )); then
  alias cat='bat --color=auto --style=plain --paging=never'
fi

# zoxide supplies z/zi while leaving the standard cd command alone.
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# Install fzf's shell keybindings/completion only when fzf is present.
if [[ -o zle && -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
  eval "$(fzf --zsh)"
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias reload='source "$ZDOTDIR/.zshrc"'
alias zshrc='${EDITOR:-vi} "$ZDOTDIR/.zshrc"'
