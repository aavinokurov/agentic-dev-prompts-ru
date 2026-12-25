#!/usr/bin/env bash
# PreToolUse hook for Bash (_agenticdev/AUTOPILOT.md, «Слияние с базой» and «Закрытие»).
# Allows only these forms of git merge, each run alone; every other git merge is denied:
#   on feature/*: git merge --no-ff --no-edit <base> · git merge --abort
#   on main, local-merge variant only: git merge --no-ff feature/<…> · git merge --abort
# Register in .claude/settings.json:
#   "hooks": {"PreToolUse": [{"matcher": "Bash",
#     "hooks": [{"type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/guard-git-merge.sh"}]}]}
set -euo pipefail

base='main'               # pull-request variant: 'origin/main'
merge_into_main='true'    # pull-request variant: 'false' — a human merges on the hosting side

input=$(cat)
command=$(jq -r '.tool_input.command // ""' <<<"$input")
cwd=$(jq -r '.cwd // ""' <<<"$input")

# A git merge command: at a line start or after ; & | ( $( — also with options such as git -C <dir> merge.
# Words inside a quoted message or a Markdown code span, git merge-base and gh pr merge do not match.
if ! grep -Eq '(^|[;&|(])[[:space:]]*git([[:space:]]+-[A-Za-z][[:space:]]+[^[:space:]]+)*[[:space:]]+merge([[:space:]]|$)' <<<"$command"; then
  exit 0
fi

trimmed=$(sed -E 's/^[[:space:]]+|[[:space:]]+$//g' <<<"$command")
branch=$(git -C "${cwd:-.}" branch --show-current 2>/dev/null || true)

case "$branch" in
  feature/*)
    [[ "$trimmed" == "git merge --no-ff --no-edit $base" || "$trimmed" == 'git merge --abort' ]] && exit 0 ;;
  main)
    if [[ "$merge_into_main" == 'true' ]]; then
      [[ "$trimmed" =~ ^git\ merge\ --no-ff\ feature/[A-Za-z0-9._/-]+$ || "$trimmed" == 'git merge --abort' ]] && exit 0
    fi ;;
esac

jq -n --arg reason "git merge is limited by .claude/hooks/guard-git-merge.sh (current branch: ${branch:-unknown}): see _agenticdev/AUTOPILOT.md." \
  '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $reason}}'
