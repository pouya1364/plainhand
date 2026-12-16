# Sourced by the other scripts. All are case-insensitive extended regexes.

# "ai" and "bot" only as whole words, so gmail, Aida, Talbot and *.ai domains pass.
# People really named Claude, Ai or Bot can set plainhand.identityPattern instead.
ID_RE=$(git config plainhand.identityPattern) ||
  ID_RE='claude|anthropic|\[bot\]|(^|[^a-z.])(ai|bot)([^a-z]|$)'

AI_NAMES='(claude|anthropic|ai([^a-z]|$))'

# Whole trailer or signature lines, so prose that mentions a tool is left alone.
LINE_RE="^co-authored-by:.*(claude|anthropic)|^[^a-z]*generated (with|by) \[?$AI_NAMES|^[a-z-]+: .*noreply@anthropic\.com|^claude-session:"
MSG_RE="$LINE_RE|🤖"

# A shell command has the message inline, so this one cannot be anchored to lines.
CMD_RE="co-authored-by:.*(claude|anthropic)|generated (with|by) \[?$AI_NAMES|noreply@anthropic\.com|claude-session:|🤖"
