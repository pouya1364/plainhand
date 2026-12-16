#!/bin/sh
# Acceptance tests in throwaway repos, isolated from your git config.
# Run the scripts under another shell with: SH=dash sh tests/test.sh
SH=${SH:-sh}
root=$(cd "$(dirname "$0")/.." && pwd)
s="$root/scripts"
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" GIT_CONFIG_NOSYSTEM=1
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL XDG_CONFIG_HOME
fails=0

# t <expected status> <label> <command...>
t() {
  want=$1 label=$2; shift 2
  [ -f "$tmp/log" ] && mv "$tmp/log" "$tmp/prev"
  "$@" >"$tmp/log" 2>&1; got=$?
  [ "$want" = fail ] && [ "$got" -ne 0 ] && got=fail
  if [ "$got" = "$want" ]; then echo "ok   $label"
  else echo "FAIL $label (status $got)"; sed 's/^/     /' "$tmp/log"; fails=1; fi
}

guard() {
  printf '{"cwd":"/x/.claude","hook_event_name":"%s","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' \
    "${2:-PreToolUse}" "$(printf '%s' "$1" | sed 's/"/\\"/g')" | $SH "$s/guard-commit.sh"
}

git init -q --bare "$tmp/remote.git"
git init -q "$tmp/repo"; cd "$tmp/repo" || exit 1

t 1 "identity: empty is refused" $SH "$s/check-identity.sh"
git config user.name Claude; git config user.email noreply@anthropic.com
t 1 "identity: AI is refused" $SH "$s/check-identity.sh"
t 2 "guard: AI git config" guard 'git commit -m x'
git config user.name "Aida Talbot"; git config user.email aida@gmail.com
t 0 "identity: gmail and ai-like substrings pass" $SH "$s/check-identity.sh"

t 2 "guard: trailer" guard 'git commit -m "x" --trailer "Co-Authored-By: Claude <noreply@anthropic.com>"'
t 2 "guard: --author" guard 'git commit --author="Claude <c@x.io>" -m x'
t 2 "guard: -c user.name" guard 'git -c user.name="AI Bot" commit -m x'
t 2 "guard: env assignment" guard 'GIT_COMMITTER_NAME=Claude git commit -m x'
t 2 "guard: PR body" guard 'gh pr create --body "Generated with [Claude Code](u)"'
t 0 "guard: clean commit" guard 'git commit -m "fix claude api client"'
t 0 "guard: human co-author" guard 'git commit -m "x" --trailer "Co-Authored-By: Jo <jo@x.io>"'
t 0 "guard: unrelated command" guard 'grep -r noreply@anthropic.com .'

printf '#!/bin/sh\ntouch "%s/old-commit-msg"\n' "$tmp" > .git/hooks/commit-msg
printf '#!/bin/sh\ncat > "%s/old-pre-push"\n' "$tmp" > .git/hooks/pre-push
printf '#!/bin/sh\ntouch "%s/old-pre-commit"\n' "$tmp" > .git/hooks/pre-commit
chmod +x .git/hooks/commit-msg .git/hooks/pre-push .git/hooks/pre-commit
t 0 "install" $SH "$s/install-git-hooks.sh"
t 0 "install is repeatable" $SH "$s/install-git-hooks.sh"

git remote add origin "$tmp/remote.git"
echo a > a; git add a
git commit -q -m "add a" -m "Why it matters." \
  -m "$(printf '\360\237\244\226 Generated with [Claude Code](u)\n\nCo-Authored-By: Claude <noreply@anthropic.com>\nCo-Authored-By: Jo <jo@x.io>')"
t 0 "commit-msg strips AI lines, keeps the rest" test "$(git log -1 --format=%B)" = "$(printf 'add a\n\nWhy it matters.\n\nCo-Authored-By: Jo <jo@x.io>')"
t 0 "commit is the developer's" test "$(git log -1 --format='%an/%cn')" = "Aida Talbot/Aida Talbot"
t 0 "existing commit-msg still runs" test -f "$tmp/old-commit-msg"
t 0 "existing pre-commit still runs" test -f "$tmp/old-pre-commit"
t 0 "post-commit check passes" guard 'git commit -m x' PostToolUse
t 0 "clean push" git push -q origin HEAD:main
t 0 "existing pre-push gets the refs" test -s "$tmp/old-pre-push"
t fail "claude/ branch rejected" git push -q origin HEAD:claude/x

t 0 "audit: clean repo" $SH "$s/audit.sh"

echo b > b; git add b; git commit -q --author="Claude <c@x.io>" -m b
t 2 "post-commit check flags AI author" guard 'git commit -m b' PostToolUse
t fail "pre-push rejects AI author" git push -q origin HEAD:main
t 0 "pre-push names the commit" grep -q 'plainhand: .*author Claude' "$tmp/prev"
git reset -q --hard HEAD~1

git config core.hooksPath .husky
mkdir .husky
printf '#!/bin/sh\ntouch "%s/husky"\n' "$tmp" > .husky/pre-commit; chmod +x .husky/pre-commit
t 0 "install over core.hooksPath" $SH "$s/install-git-hooks.sh"
git commit -q --allow-empty -m c
t 0 "hook manager's hook still runs" test -f "$tmp/husky"

msg() { printf "$1" > "$tmp/msg"; $SH "$s/commit-msg" "$tmp/msg"; cat "$tmp/msg"; }
t 0 "commit-msg keeps a subject with a robot emoji" test "$(msg '\360\237\244\226 add bot\n\nbody\n')" = "$(printf 'add bot\n\nbody')"
t 0 "commit-msg keeps prose about the address" test "$(msg 'fix filter\n\nMatch noreply@anthropic.com too.\n')" = "$(printf 'fix filter\n\nMatch noreply@anthropic.com too.')"

git init -q --bare "$tmp/fork.git"; git remote add fork "$tmp/fork.git"
git commit -q --allow-empty --author="dependabot[bot] <d@x.io>" -m "bump"
git push -q --no-verify origin HEAD:main
t 0 "pre-push accepts commits already on another remote" git push -q fork HEAD:main
git commit -q --allow-empty -m "filter mail" -m "Match noreply@anthropic.com too."
t 0 "pre-push accepts prose about the address" git push -q origin HEAD:main

git config plainhand.identityPattern anthropic
git config user.name "Claude Dupont"
t 0 "identity pattern can be overridden" $SH "$s/check-identity.sh"
git config --unset plainhand.identityPattern; git config user.name "Aida Talbot"

touch .git/plainhand-hooks/post-merge
t 0 "reinstall" $SH "$s/install-git-hooks.sh"
t 0 "reinstall keeps hooks other tools added" test -f .git/plainhand-hooks/post-merge

rm -f "$tmp/husky"; mv "$tmp/repo" "$tmp/moved"; cd "$tmp/moved" || exit 1
t 0 "reinstall after moving the repo" $SH "$s/install-git-hooks.sh"
git commit -q --allow-empty -m d
t 0 "original hooks still run after the move" test -f "$tmp/husky"

t 2 "audit: bad commit count is an error" $SH "$s/audit.sh" abc

printf '// Step 1: load\nlog("\360\237\244\226")\n' > x.js
t 1 "audit: findings" $SH "$s/audit.sh"
cp "$tmp/log" "$tmp/findings"
t 0 "audit: step narration" grep -q 'x.js | 1 | step narration' "$tmp/findings"
t 0 "audit: emoji" grep -q 'x.js | 2 | emoji' "$tmp/findings"

mkdir "$tmp/plain"; cd "$tmp/plain" || exit 1
t fail "install outside a repo fails" $SH "$s/install-git-hooks.sh"
t 0 "and leaves nothing behind" test ! -e plainhand-hooks

exit $fails
