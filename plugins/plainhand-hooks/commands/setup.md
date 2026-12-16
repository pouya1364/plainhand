---
description: Turn off AI attribution, exclude tooling files and install the plainhand git hooks in this repository
disable-model-invocation: true
---

Set up the current repository. Stop at the first step that fails.

1. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-identity.sh"`. If it fails, ask the developer for their real name and email and set them with `git config`. Never guess or invent them. If the developer says a flagged name really is theirs, run `git config plainhand.identityPattern '\[bot\]|anthropic'` instead. Run it again. If it passes, show the values and confirm they are the ones meant for this repository.
2. Ask whether to write the attribution setting to the project (`.claude/settings.json`, default) or the user (`~/.claude/settings.json`). Merge into the existing JSON without touching other keys:
   `"attribution": { "commit": "", "pr": "", "sessionUrl": false }`
   On Claude Code older than 2.0.62 (`claude --version`), write `"includeCoAuthoredBy": false` instead.
3. Ask whether the team commits `CLAUDE.md` or `.claude/`. For whatever it does not, append `CLAUDE.md`, `CLAUDE.local.md` and `.claude/` to the file printed by `git rev-parse --git-path info/exclude`, skipping lines already there. Do not edit `.gitignore`. Exclude has no effect on tracked files; report any from `git ls-files CLAUDE.md .claude`.
4. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/install-git-hooks.sh"`.
5. Report what changed in a few lines.
