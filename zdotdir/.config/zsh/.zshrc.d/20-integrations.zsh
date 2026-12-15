# Sensible defaults that fall back cleanly when optional tools are absent.
if (( ! $+parameters[EDITOR] )); then
  if (( $+commands[vim] )); then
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
if [[ -o zle ]] && (( $+commands[fzf] )); then
  # Compact, bottom-up history picker; retain terminal colors for theme matching.
  if (( ! $+parameters[FZF_CTRL_R_OPTS] )); then
    export FZF_CTRL_R_OPTS="--height=60% --layout=reverse --border=rounded --border-label=' History ' --info=inline-right --prompt=''"
  fi
  eval "$(fzf --zsh)"
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias reload='source "$ZDOTDIR/.zshrc"'
alias zshrc='${EDITOR:-vi} "$ZDOTDIR/.zshrc"'
