# shellcheck shell=bash
_prompt_git_segment() {
  command -v git >/dev/null 2>&1 || return 0
  local branch mark='' keep color=''
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
  if (( ${#branch} > PROMPT_MAX_BRANCH_LEN )); then
    keep=$((PROMPT_MAX_BRANCH_LEN - 3))
    (( keep < 1 )) && keep=1
    branch="${branch:0:keep}..."
  fi
  if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
    mark=$PROMPT_DIRTY_MARK
  fi
  color=$PROMPT_GIT_COLOR
  printf '\033[%sm%s%s%s\033[0m%s' "$color" "$PROMPT_GIT_PREFIX" "$branch" "$mark" "$PROMPT_SEPARATOR"
}
