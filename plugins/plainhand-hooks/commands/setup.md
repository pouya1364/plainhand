---
description: Install the plainhand git hooks in this repository
disable-model-invocation: true
---

Install the git hooks in the current repository. Stop at the first step that fails.

1. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-identity.sh"`. If it fails, ask the developer for their real name and email and set them with `git config`. Never guess or invent them. If the developer says a flagged name really is theirs, run `git config plainhand.identityPattern '\[bot\]|anthropic'` instead. Run it again.
2. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/install-git-hooks.sh"`.
3. Report what changed in a few lines. If the plainhand plugin is installed, mention that `/plainhand:setup` turns off attribution at the source.
