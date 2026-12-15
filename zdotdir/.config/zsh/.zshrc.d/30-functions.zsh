# Copy a selected path to the system clipboard and print it for command reuse.
_zsh_copy_path() {
  local selected_path="$1"

  if command -v wl-copy >/dev/null 2>&1; then
    print -rn -- "$selected_path" | command wl-copy || return
  elif command -v xclip >/dev/null 2>&1; then
    print -rn -- "$selected_path" | command xclip -selection clipboard || return
  elif command -v xsel >/dev/null 2>&1; then
    print -rn -- "$selected_path" | command xsel --clipboard --input || return
  elif command -v pbcopy >/dev/null 2>&1; then
    print -rn -- "$selected_path" | command pbcopy || return
  elif command -v clip.exe >/dev/null 2>&1; then
    print -rn -- "$selected_path" | command clip.exe || return
  else
    print -u2 -- 'path picker: no clipboard utility found; printing the path only'
  fi

  print -r -- "$selected_path"
}

# Pick a file or directory under the given root (default: current directory).
# The selection is copied and printed; it is not opened or used to change CWD.
_zsh_pick_and_copy() {
  local kind="$1" root="${2:-.}" find_type fd_type preview selected
  (( $+commands[fzf] )) || { print -u2 'path picker: fzf is not installed'; return 127; }
  [[ -d "$root" ]] || { print -u2 "path picker: not a directory: $root"; return 2; }
  root=$(command realpath -- "$root") || return

  case "$kind" in
    file)
      find_type=f
      fd_type=file
      if (( $+commands[bat] )); then
        preview='bat --color=always --style=numbers --line-range :300 -- {}'
      else
        preview='file --brief -- {}'
      fi
      ;;
    directory)
      find_type=d
      fd_type=directory
      if (( $+commands[eza] )); then
        preview='eza --icons=auto --tree --level 2 -- {}'
      else
        preview='ls -la -- {}'
      fi
      ;;
    *)
      print -u2 -- "path picker: unsupported entry type '$kind'"
      return 2
      ;;
  esac

  if (( $+commands[fd] )); then
    selected=$(command fd --absolute-path --hidden --exclude .git --type "$fd_type" . "$root" |
      command fzf --height=70% --reverse --preview="$preview" --preview-window=right:60%:wrap) || return
  else
    selected=$(command find "$root" -type "$find_type" \
      -not -path '*/.git' -not -path '*/.git/*' -print 2>/dev/null |
      command fzf --height=70% --reverse --preview="$preview" --preview-window=right:60%:wrap) || return
  fi

  [[ -n "$selected" ]] || return 0
  _zsh_copy_path "$selected"
}

# Fuzzy-pick a file or directory, copy its absolute path, and print it.
f() { _zsh_pick_and_copy file "$@" }
d() { _zsh_pick_and_copy directory "$@" }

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

# Clone a selected repository from the authenticated GitHub account.
ghc() {
  (( $+commands[gh] )) || { print -u2 'ghc: GitHub CLI is not installed'; return 127; }
  (( $+commands[fzf] )) || { print -u2 'ghc: fzf is not installed'; return 127; }

  local repo
  repo=$(command gh repo list --limit 1000 --json nameWithOwner --jq '.[].nameWithOwner' |
    command fzf --height=70% --reverse --preview 'gh repo view {}' --preview-window=right:60%:wrap) || return
  [[ -n "$repo" ]] || return 0
  command gh repo clone "$repo"
}

# Choose packages with fzf, then pass them to paru for its normal confirmation.
parus() {
  (( $+commands[paru] )) || { print -u2 'parus: paru is not installed'; return 127; }
  (( $+commands[fzf] )) || { print -u2 'parus: fzf is not installed'; return 127; }

  local selected
  local -a packages
  selected=$(command paru -Slq |
    command fzf --multi --height=70% --reverse --preview 'paru -Si {}' --preview-window=right:60%:wrap) || return
  [[ -n "$selected" ]] || return 0
  packages=( ${(f)selected} )
  command paru -S -- "${packages[@]}"
}

parur() {
  (( $+commands[paru] )) || { print -u2 'parur: paru is not installed'; return 127; }
  (( $+commands[fzf] )) || { print -u2 'parur: fzf is not installed'; return 127; }

  local selected
  local -a packages
  selected=$(command paru -Qeq |
    command fzf --multi --height=70% --reverse --preview 'paru -Qi {}' --preview-window=right:60%:wrap) || return
  [[ -n "$selected" ]] || return 0
  packages=( ${(f)selected} )
  command paru -Rns -- "${packages[@]}"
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

# Unset simple NAME=value and export NAME=value assignments from a loaded env file.
unloadenv() {
  local env_file="${1:-.env}" name
  [[ -r "$env_file" ]] || { print -u2 "unloadenv: cannot read '$env_file'"; return 1; }

  while IFS= read -r name; do
    unset "$name"
  done < <(command sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=.*/\2/p' "$env_file")

  print -- "Unloaded environment from '$env_file'"
}
