# plainhand-hooks

Optional add-on to [plainhand](../plainhand). It enforces with shell hooks what plainhand asks of Claude.

## Install

Claude Code:

    /plugin install plainhand-hooks --marketplace pouya1364/plainhand

Codex (the hooks ask for your approval before they run):

    codex plugin marketplace add pouya1364/plainhand
    codex plugin add plainhand-hooks@plainhand

## What it runs

Everything is POSIX shell in `scripts/`. Nothing is downloaded and the scripts make no network requests.

| Part | Effect |
| --- | --- |
| Claude Code hook | runs around every Bash call Claude makes; blocks commit, push and PR commands carrying an AI identity or attribution, and checks the commit afterwards |
| `commit-msg` | strips AI trailers, signature lines and robot emoji, including from commits made outside Claude |
| `pre-push` | rejects AI authors, committers, attribution and `claude/` branches |
| `/plainhand-hooks:setup` | checks your identity, empties the `attribution` key in the Claude Code settings file you choose, adds `CLAUDE.md` and `.claude/` to `.git/info/exclude`, and installs the two git hooks in the current repository |
| `/plainhand-hooks:audit` | scripted, read-only audit |

Human `Co-Authored-By` trailers are kept. The Claude Code hook is active as soon as the plugin is enabled; the git hooks need setup in each repository.

Output from blocked commands, setup and the audit, including your git name and email, becomes part of your Claude Code session. Nothing is sent to the author.

## Git hooks

They live in `.git/plainhand-hooks`, and `core.hooksPath` points there. Existing hooks run first. Run setup again if you add a hook, move the repository, or a hook manager such as husky resets `core.hooksPath`.

To uninstall: `git config --unset core.hooksPath`, or set it back to the value of `git config plainhand.previousHooks` if there is one. Then remove the `attribution` key and the exclude lines.

## Limits

- `ai` and `bot` match as whole words, so people really named Claude, Ai or Bot are rejected. Set your own pattern: `git config plainhand.identityPattern '\[bot\]|anthropic'`.
- Messages passed by file (`-F`, `--body-file`) are caught for commits by `commit-msg`, but not for PR bodies.
- `--no-verify` skips git hooks.
- The comment checks in the audit are heuristics.

## Troubleshooting

- A push is rejected: the output lists the commits and how to fix them. Commits already on any remote are not checked.
- Hooks do not run: check `git config core.hooksPath`, then run setup again.

## Test

```
sh tests/test.sh
```
