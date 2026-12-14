# History is shared between terminals/sessions and kept outside the config tree.
_zsh_history_dir="${XDG_STATE_HOME:-$HOME/.local/state}/zsh"
[[ -d "$_zsh_history_dir" ]] || command mkdir -p -- "$_zsh_history_dir"
HISTFILE="${_zsh_history_dir}/history"
HISTSIZE=10000
SAVEHIST=10000

setopt append_history
setopt share_history
setopt extended_history
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

# Emacs-style command-line editing is the common default in Zsh.
bindkey -e
