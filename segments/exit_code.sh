# shellcheck shell=bash
_prompt_exit_segment() {
  local status=$1 color prefix
  if (( status == 0 )); then
    return 0
  fi
  color=$PROMPT_FAIL_COLOR
  prefix=$PROMPT_EXIT_PREFIX
  printf '\033[%sm%s%s\033[0m%s' "$color" "$prefix" "$status" "$PROMPT_SEPARATOR"
}
