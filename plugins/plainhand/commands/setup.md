---
description: Check that commits in this repository will carry the developer's own name and email
disable-model-invocation: true
---

Check the current repository for plainhand. Stop at the first step that fails.

1. Look up the name and email git will use for commits here and show them. If either is empty, or names Claude, Anthropic, an AI or a bot, ask the developer for their real name and email, and set those for this repository only. Never guess or invent them. A person can really be named Claude; if the developer says so, accept it. Otherwise ask the developer to confirm the values are the ones meant for this repository.
2. Read the last 20 commit messages and the branch names, and describe the conventions you see in one or two lines. Ask the developer to correct anything that is wrong.
3. Tell the developer that Claude Code has its own attribution setting for commits and pull requests, described in the Claude Code documentation, which they can empty themselves. Do not change it for them.
4. Report the result in a few lines.
