# ~/.config/zsh/.zshrc — interactive startup.
[[ -o interactive ]] || return

# Print Fastfetch before P10k's instant-prompt preamble when output is a terminal.
# Skip it in tmux panes and when interactive shell output is redirected.
if [[ -t 1 && -z ${TMUX:-} ]] && (( $+commands[fastfetch] )); then
  command fastfetch
fi

# Avoid an interactive P10k setup wizard on a fresh machine or inside automation.
# A local ~/.p10k.zsh can still override the default prompt below.
export POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true

# Powerlevel10k instant prompt belongs before plugin setup and other slow work.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set completion styles before ez-compinit initializes completion.
source "$ZDOTDIR/.zshrc.d/00-completion.zsh"

# Install Antidote once, then let it install/load the bundles in the manifest.
_ANTIDOTE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/antidote"
if [[ ! -r "$_ANTIDOTE_DIR/antidote.zsh" ]]; then
  if (( $+commands[git] )); then
    command mkdir -p -- "${_ANTIDOTE_DIR:h}"
    command git clone --depth=1 https://github.com/mattmc3/antidote.git "$_ANTIDOTE_DIR"
  else
    print -u2 -- 'zsh: Git is required to bootstrap Antidote; continuing without plugins.'
  fi
fi

if [[ -r "$_ANTIDOTE_DIR/antidote.zsh" ]]; then
  source "$_ANTIDOTE_DIR/antidote.zsh"
  _ANTIDOTE_STATIC="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/plugins.zsh"
  command mkdir -p -- "${_ANTIDOTE_STATIC:h}"
  antidote load "$ZDOTDIR/.zsh_plugins.txt" "$_ANTIDOTE_STATIC"
else
  print -u2 -- 'zsh: Antidote is unavailable; continuing without plugins.'
fi
unset _ANTIDOTE_DIR _ANTIDOTE_STATIC

# OSC 4 override for semantic Zsh green. Avoid adding terminal escapes to pipes
# or logs when an interactive shell was launched with redirected stdout.
if [[ -t 1 ]]; then
  print -Pn '\e]4;2;#8aac8b\a'
fi

# Modules are deliberately ordered and kept small. Hidden files (e.g. secrets)
# are not globbed; machine-local settings belong in ~/.zshrc.local.
for _rc in "$ZDOTDIR"/.zshrc.d/[1-9][0-9]-*.zsh(N); do
  source "$_rc"
done
unset _rc

# Load managed prompt defaults first; machine-local overrides take precedence.
[[ -r "$ZDOTDIR/.p10k.zsh" ]] && source "$ZDOTDIR/.p10k.zsh"
[[ -r "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# To customize prompt, run `p10k configure` or edit "$ZDOTDIR/.p10k.zsh".
