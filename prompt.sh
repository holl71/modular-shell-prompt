# shellcheck shell=bash
# Modular Bash prompt. Source this file from .bashrc.

PROMPT_CONFIG="${PROMPT_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/shell-prompt/prompt.toml}"
PROMPT_SYMBOL='$'
PROMPT_SEPARATOR=' '
PROMPT_SHOW_GIT=1
PROMPT_SHOW_EXIT=1
PROMPT_MAX_BRANCH_LEN=32
PROMPT_FAIL_COLOR='31'
PROMPT_GIT_COLOR='36'
PROMPT_GIT_PREFIX='git:'
PROMPT_DIRTY_MARK='*'
PROMPT_EXIT_PREFIX='exit:'

_prompt_bool() {
  case "$1" in
    true|1) printf '1' ;;
    *) printf '0' ;;
  esac
}

_prompt_int() {
  case "$1" in
    ''|*[!0-9]*) printf '%s' "$2" ;;
    *) printf '%s' "$1" ;;
  esac
}

_prompt_unquote() {
  local quote='"' value=$1
  if [[ $value == "$quote"*"$quote" ]]; then
    value=${value#"$quote"}
    value=${value%"$quote"}
  fi
  printf '%s' "$value"
}

_prompt_apply() {
  local section=$1 key=$2 value=$3
  case "$section.$key" in
    prompt.symbol) PROMPT_SYMBOL=$value ;;
    prompt.separator) PROMPT_SEPARATOR=$value ;;
    prompt.show_git) PROMPT_SHOW_GIT=$(_prompt_bool "$value") ;;
    prompt.show_exit) PROMPT_SHOW_EXIT=$(_prompt_bool "$value") ;;
    prompt.max_branch_len) PROMPT_MAX_BRANCH_LEN=$(_prompt_int "$value" "$PROMPT_MAX_BRANCH_LEN") ;;
    prompt.fail_color) PROMPT_FAIL_COLOR=$value ;;
    prompt.git_color) PROMPT_GIT_COLOR=$value ;;
    git.prefix) PROMPT_GIT_PREFIX=$value ;;
    git.dirty_mark) PROMPT_DIRTY_MARK=$value ;;
    exit.prefix) PROMPT_EXIT_PREFIX=$value ;;
  esac
}

_prompt_load_config() {
  [[ -r $PROMPT_CONFIG ]] || return 0
  local section='' line key value
  while IFS= read -r line || [[ -n $line ]]; do
    [[ -z ${line//[[:space:]]/} ]] && continue
    [[ $line == '#'* ]] && continue
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    if [[ $line == \[*\] ]]; then
      section=${line:1:${#line}-2}
      continue
    fi
    if [[ $line == *=* ]]; then
      key=${line%%=*}
      value=${line#*=}
      key=${key//[[:space:]]/}
      value=${value#"${value%%[![:space:]]*}"}
      value=${value%"${value##*[![:space:]]}"}
      _prompt_apply "$section" "$key" "$(_prompt_unquote "$value")"
    fi
  done < "$PROMPT_CONFIG"
}

_prompt_root() {
  local source=${BASH_SOURCE[0]}
  if [[ $source == */* ]]; then
    printf '%s\n' "${source%/*}"
  else
    printf '%s\n' "."
  fi
}

_PROMPT_ROOT=$(_prompt_root)
# shellcheck source=segments/git.sh
source "$_PROMPT_ROOT/segments/git.sh"
# shellcheck source=segments/exit_code.sh
source "$_PROMPT_ROOT/segments/exit_code.sh"

_prompt_load_config

_prompt_render() {
  local status=$?
  local exit_segment='' git_segment=''
  if [[ $PROMPT_SHOW_EXIT -eq 1 ]]; then
    exit_segment=$(_prompt_exit_segment "$status")
  fi
  if [[ $PROMPT_SHOW_GIT -eq 1 ]]; then
    git_segment=$(_prompt_git_segment)
  fi
  PS1="${exit_segment}${git_segment}${PROMPT_SYMBOL}${PROMPT_SEPARATOR}"
}

if [[ ${PROMPT_COMMAND:-} != *_prompt_render* ]]; then
  PROMPT_COMMAND="_prompt_render${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
