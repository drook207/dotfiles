# zsh ports of the fish functions in ~/.config/fish/functions

# Start yazi and cd into the directory it was left in (yazi's shell wrapper)
y() {
  local tmp cwd
  tmp=$(mktemp -t "yazi-cwd.XXXXXX")
  yazi "$@" --cwd-file="$tmp"
  cwd=$(<"$tmp")
  [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# Fail with a message unless running inside a herdr pane
_herdr_require() {
  if [[ -z $HERDR_PANE_ID ]]; then
    print -u2 "You must start herdr to use $1."
    return 1
  fi
}

# Split a herdr pane without focusing it and print the new pane's id
# Usage: _herdr_split <pane_id> <right|down> <ratio> <cwd>
_herdr_split() {
  herdr pane split "$1" --direction "$2" --ratio "$3" --cwd "$4" --no-focus |
    jq -r '.result.pane.pane_id'
}

# Herdr Dev Layout: editor (left), AI (right), terminal (bottom 15 %).
# Usage: hdl <ai> [<second_ai>]     e.g. hdl claude
hdl() {
  if (( $# < 1 )); then
    print -u2 "Usage: hdl <ai> [<second_ai>]"
    return 1
  fi
  _herdr_require hdl || return 1

  local dir=$PWD editor_pane=$HERDR_PANE_ID ai_pane ai2_pane
  herdr tab rename "$HERDR_TAB_ID" "${dir:t}" >/dev/null

  _herdr_split "$editor_pane" down 0.85 "$dir" >/dev/null
  ai_pane=$(_herdr_split "$editor_pane" right 0.7 "$dir")

  if [[ -n $2 ]]; then
    ai2_pane=$(_herdr_split "$ai_pane" down 0.5 "$dir")
    herdr pane run "$ai2_pane" "$2" >/dev/null
  fi
  herdr pane run "$ai_pane" "$1" >/dev/null
  herdr pane run "$editor_pane" "$EDITOR ." >/dev/null
}

# Run hdl in one tab per subdirectory of the current directory.
# Usage: hdlm <ai> [<second_ai>]
hdlm() {
  if (( $# < 1 )); then
    print -u2 "Usage: hdlm <ai> [<second_ai>]"
    return 1
  fi
  _herdr_require hdlm || return 1

  local base=$PWD hdl_command="hdl ${(j: :)${(q)@}}" first=1 dir pane
  herdr workspace rename "$HERDR_WORKSPACE_ID" "${base:t}" >/dev/null

  for dir in $base/*(/N); do
    if (( first )); then
      herdr pane run "$HERDR_PANE_ID" "cd ${(q)dir} && $hdl_command" >/dev/null
      first=0
    else
      pane=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$dir" --no-focus |
        jq -r '.result.root_pane.pane_id')
      herdr pane run "$pane" "$hdl_command" >/dev/null
    fi
  done
}

# Herdr Dev Square: editor | lazygit / terminal | AI, in four equal panes.
# Usage: hds [<ai>]     (default: claude)
hds() {
  _herdr_require hds || return 1

  local ai=${1:-claude} dir=$PWD editor_pane=$HERDR_PANE_ID
  local terminal_pane git_pane ai_pane
  herdr tab rename "$HERDR_TAB_ID" "${dir:t}" >/dev/null

  terminal_pane=$(_herdr_split "$editor_pane" down 0.5 "$dir")
  git_pane=$(_herdr_split "$editor_pane" right 0.5 "$dir")
  ai_pane=$(_herdr_split "$terminal_pane" right 0.5 "$dir")

  herdr pane run "$editor_pane" "$EDITOR ." >/dev/null
  herdr pane run "$git_pane" lazygit >/dev/null
  herdr pane run "$ai_pane" "$ai" >/dev/null
}

# Herdr Swarm Layout: tile <count> panes in a grid, same command in each.
# Usage: hsl <pane_count> <command>     e.g. hsl 4 claude
hsl() {
  if (( $# < 2 )); then
    print -u2 "Usage: hsl <pane_count> <command>"
    return 1
  fi
  _herdr_require hsl || return 1

  local -i count=$1 cols=1 k index rows j
  shift
  local cmd="$*" dir=$PWD col last pane
  herdr tab rename "$HERDR_TAB_ID" "${dir:t}" >/dev/null

  # ceil(sqrt(count)) columns
  while (( cols * cols < count )); do (( cols++ )); done

  # Split the rightmost column off at 1/(n-k+1) so columns are even, left to right
  local -a columns=($HERDR_PANE_ID) panes=()
  for (( k = 1; k < cols; k++ )); do
    columns+=($(_herdr_split "$columns[-1]" right "$(printf '%.4f' $(( 1.0 / (cols - k + 1) )))" "$dir"))
  done

  # Split each column into its share of rows, evenly, top to bottom
  for (( index = 0; index < cols; index++ )); do
    col=$columns[index+1]
    rows=$(( count / cols ))
    (( index < count % cols )) && (( rows++ ))
    panes+=($col)
    last=$col
    for (( j = 1; j < rows; j++ )); do
      last=$(_herdr_split "$last" down "$(printf '%.4f' $(( 1.0 / (rows - j + 1) )))" "$dir")
      panes+=($last)
    done
  done

  for pane in $panes; do
    herdr pane run "$pane" "$cmd" >/dev/null
  done
}

# Inside herdr: name the tab after the current folder (like tmux automatic-rename).
# herdr has no built-in option for this, so rename the tab on every cd.
if [[ -n $HERDR_TAB_ID ]] && (( $+commands[herdr] )); then
  _herdr_tab_name() {
    local name
    if [[ $PWD == $HOME ]]; then name='~'; else name=${${PWD:t}:-/}; fi
    [[ $name == $_herdr_tab_last ]] && return
    _herdr_tab_last=$name
    herdr tab rename "$HERDR_TAB_ID" "$name" &>/dev/null &!
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd _herdr_tab_name
  _herdr_tab_name
fi
