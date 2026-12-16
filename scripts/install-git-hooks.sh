#!/bin/sh
# Installs into .git/plainhand-hooks so nothing lands in the working tree.
# Re-run after adding hooks or after a hook manager resets core.hooksPath.
set -e
src=$(cd "$(dirname "$0")" && pwd)
common=$(git rev-parse --git-common-dir)
common=$(cd "$common" && pwd)
dest="$common/plainhand-hooks"

current=$(git config --path core.hooksPath || true)
if [ -n "$current" ] && [ "$current" != "$dest" ]; then
  git config plainhand.previousHooks "$current"
elif [ -z "$current" ]; then
  git config --unset plainhand.previousHooks || true
fi
prev=$(git config --path plainhand.previousHooks || echo "$common/hooks")
case $prev in /*) ;; *) prev="$(git rev-parse --show-toplevel)/$prev" ;; esac

rm -rf "$dest"
mkdir -p "$dest"
cp "$src/patterns.sh" "$dest/"
cp "$src/commit-msg" "$dest/plainhand-commit-msg"
cp "$src/pre-push" "$dest/plainhand-pre-push"

names="commit-msg pre-push"
for f in "$prev"/*; do
  case $f in *.sample) continue ;; esac
  if [ -f "$f" ] && [ -x "$f" ]; then names="$names ${f##*/}"; fi
done
for n in $names; do
  cp "$src/chain" "$dest/$n"
  chmod +x "$dest/$n"
done

git config core.hooksPath "$dest"
echo "plainhand hooks installed in $dest (chaining to $prev)"
