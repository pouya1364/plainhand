#!/bin/sh
# Claude Code Pre/PostToolUse hook for Bash. Exit 2 sends stderr back to the model.
. "$(dirname "$0")/patterns.sh"

input=$(cat)
cmd=$(printf '%s' "$input" | sed -nE 's/.*"command" *: *"(([^"\\]|\\.)*)".*/\1/p' | sed 's/\\"/"/g')

has() { printf '%s\n' "$cmd" | grep -qiE -e "$1"; }
block() { echo "plainhand: $1" >&2; exit 2; }

has 'git( +[^;&|]*)? +(commit|push)|gh +pr ' || exit 0

if printf '%s' "$input" | grep -q '"hook_event_name" *: *"PostToolUse"'; then
  has 'git( +[^;&|]*)? +commit' || exit 0
  git log -1 --format='%an <%ae>%n%cn <%ce>' 2>/dev/null | grep -qiE -e "$ID_RE" &&
    block "the last commit has an AI identity. Fix git config, then: git commit --amend --reset-author --no-edit"
  git log -1 --format=%B 2>/dev/null | grep -qiE -e "$MSG_RE" &&
    block "the last commit message has AI attribution. Amend it with a clean message."
  exit 0
fi

value="(\"[^\"]*\"|'[^']*'|[^ \"']*)"
printf '%s\n' "$cmd" |
  grep -oiE -e "(--author[= ]|user\.(name|email)=|GIT_(AUTHOR|COMMITTER)_(NAME|EMAIL)=)$value" |
  grep -qiE -e "$ID_RE" &&
  block "AI identity in the command. Drop the override and commit with the developer's git config."

has 'git( +[^;&|]*)? +commit|gh +pr ' && has "$CMD_RE" &&
  block "AI attribution in the message. Remove the trailer or signature line and retry."

if has 'git( +[^;&|]*)? +commit'; then
  { git var GIT_AUTHOR_IDENT; git var GIT_COMMITTER_IDENT; } 2>/dev/null | grep -qiE -e "$ID_RE" &&
    block "git identity is an AI or bot. Ask the developer for their name and email; do not invent one."
fi
exit 0
