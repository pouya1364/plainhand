# Sourced by the other scripts. All are case-insensitive extended regexes.

# "ai" and "bot" only as whole words, so gmail, Aida, Talbot and *.ai domains pass.
ID_RE='claude|anthropic|\[bot\]|(^|[^a-z.])(ai|bot)([^a-z]|$)'

AI_NAMES='(claude|anthropic|ai([^a-z]|$))'
MSG_RE="co-authored-by:.*(claude|anthropic)|generated (with|by) \[?$AI_NAMES|noreply@anthropic\.com|claude-session:|🤖"

# commit-msg only drops whole trailer/signature lines, not prose that mentions a tool.
LINE_RE="^co-authored-by:.*(claude|anthropic)|^[^a-z]*generated (with|by) \[?$AI_NAMES|noreply@anthropic\.com|^claude-session:|🤖"
