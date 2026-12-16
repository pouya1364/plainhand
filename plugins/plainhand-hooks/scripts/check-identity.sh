#!/bin/sh
. "$(dirname "$0")/patterns.sh"

status=0
for key in user.name user.email; do
  val=$(git config "$key")
  if [ -z "$val" ]; then
    echo "$key is empty" >&2; status=1
  elif printf '%s\n' "$val" | grep -qiE -e "$ID_RE"; then
    echo "$key looks like an AI or bot: $val" >&2; status=1
  else
    echo "$key = $val"
  fi
done
exit $status
