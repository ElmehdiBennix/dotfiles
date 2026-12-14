# Fuzzy directory jump, scoped to the current tree to avoid slow whole-home scans.
c() {
  (( $+commands[fzf] )) || { print -u2 'c: fzf is not installed'; return 127; }

  local preview='command ls -la -- {}'
  (( $+commands[eza] )) && preview='eza --icons=auto --long --tree --level 2 -- {}'

  local dir
  if (( $+commands[fd] )); then
    dir=$(fd --type d --hidden --exclude .git . . 2>/dev/null | fzf --height=40% --preview="$preview")
  else
    dir=$(command find . -type d -not -path '*/.git/*' 2>/dev/null | fzf --height=40% --preview="$preview")
  fi
  [[ -n "$dir" ]] && cd -- "$dir"
}

# Attach to a selected session, or switch clients when already inside tmux.
tmuxat() {
  (( $+commands[tmux] )) || { print -u2 'tmuxat: tmux is not installed'; return 127; }
  (( $+commands[fzf] )) || { print -u2 'tmuxat: fzf is not installed'; return 127; }

  local session
  session=$(command tmux list-sessions -F '#S' 2>/dev/null | fzf --height='~100%' --reverse --border=rounded --border-label=' tmux sessions ' --padding=1) || return
  [[ -n "$session" ]] || return 0

  if [[ -n ${TMUX:-} ]]; then
    command tmux switch-client -t "$session"
  else
    command tmux attach-session -t "$session"
  fi
}

# Load a trusted shell-format .env file and export its assignments.
# Sourcing executes shell code; never use this on untrusted files.
loadenv() {
  local env_file="${1:-.env}"
  [[ -r "$env_file" ]] || { print -u2 "loadenv: cannot read '$env_file'"; return 1; }
  setopt localoptions allexport
  source "$env_file"
  print -- "Loaded environment from '$env_file'"
}
