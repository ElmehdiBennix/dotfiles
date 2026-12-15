# ~/.zshenv — minimal environment; runs for every Zsh, including scripts.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Optional machine-local variables (for example API credentials); never stowed.
[[ -r "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"

# Keep the interactive config and its modules under XDG_CONFIG_HOME.
# Zsh uses this in-process; don't export it to session managers or child apps.
ZDOTDIR="$XDG_CONFIG_HOME/zsh"
typeset +x ZDOTDIR

# Add common per-user command directories without duplicating PATH entries.
typeset -gU path
path=( "$HOME/.local/bin" "$HOME/bin" $path )
