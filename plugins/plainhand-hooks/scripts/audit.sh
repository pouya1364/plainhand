#!/bin/sh
# Read-only report. Usage: audit.sh [number-of-commits]. Exit 1 if anything is found.
. "$(dirname "$0")/patterns.sh"

n=${1:-50}
case $n in *[!0-9]*) echo "usage: audit.sh [number-of-commits]" >&2; exit 2 ;; esac
top=$(git rev-parse --show-toplevel) && cd "$top" || exit 2
out=$(mktemp) && files=$(mktemp) || exit 2
trap 'rm -f "$out" "$files"' EXIT

row() { printf '%s | %s | %s | %s\n' "$1" "$2" "$3" "$4" >> "$out"; }

for c in $(git rev-list -n "$n" HEAD 2>/dev/null); do
  h=$(git rev-parse --short "$c")
  git log -1 --format='%an <%ae>%n%cn <%ce>' "$c" | grep -qiE -e "$ID_RE" &&
    row "commit $h" - "AI author or committer" "amend with --reset-author"
  git log -1 --format=%B "$c" | grep -qiE -e "$MSG_RE" &&
    row "commit $h" - "AI attribution in message" "reword the commit"
done

{
  git -c core.quotePath=false diff --name-only HEAD 2>/dev/null
  git -c core.quotePath=false diff --name-only '@{upstream}...HEAD' 2>/dev/null ||
    git -c core.quotePath=false diff --name-only origin/HEAD...HEAD 2>/dev/null
  git -c core.quotePath=false ls-files --others --exclude-standard
} | sort -u > "$files"

# scan <file> <issue> <fix> <grep args...>
scan() {
  f=$1 issue=$2 fix=$3
  shift 3
  LC_ALL=C grep -nI "$@" -- "$f" 2>/dev/null | cut -d: -f1 |
    while read -r line; do row "$f" "$line" "$issue" "$fix"; done
}

mark='(//|#|/\*|--|^ *\*) *'
while IFS= read -r f; do
  [ -f "$f" ] || continue
  # \360\237 is the UTF-8 prefix shared by most emoji.
  scan "$f" "emoji" "remove it" -e "$(printf '\360\237')" -e '✅' -e '❌' -e '✨' -e '⚠' -e '⭐'
  case $f in *.md|*.mdx|*.txt) continue ;; esac
  scan "$f" "step narration" "delete the comment" -iE -e "${mark}step +[0-9]"
  scan "$f" "banner comment" "delete the banner" -E -e '^ *(//|#|/\*) *(={4,}|-{4,}|\*{4,}|#{4,})'
  scan "$f" "restates the code?" "delete, or say why" -iE -e \
    "(//|#) *(initiali[sz]e|create|set|get|return|loop|iterate|check|increment|define|import|call)s? (the|a|an|through|over|if) "
done < "$files"

git ls-files -- CLAUDE.md '*/CLAUDE.md' CLAUDE.local.md '.claude/*' '*/.claude/*' |
  while IFS= read -r f; do row "$f" - "tracked AI tooling file" "git rm --cached, unless the team wants it"; done

git for-each-ref --format='%(refname:short)' refs/heads/claude |
  while read -r b; do row "branch $b" - "AI branch name" "git branch -m $b feature/<name>"; done

if [ -s "$out" ]; then
  echo "file | line | issue | suggested fix"
  cat "$out"
  exit 1
fi
echo "clean"
