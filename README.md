# plainhand

A Claude Code plugin that keeps AI-assisted code and commits in your own name and style. It turns off and removes Claude attribution in commits and pull requests, and asks Claude to follow your repository's conventions.

## Install

```
claude plugin marketplace add pouya1364/plainhand
claude plugin install plainhand@plainhand
```

Or try it for one session: `claude --plugin-dir /path/to/plainhand`. Then run `/plainhand:setup` in each repository.

## What it does

| Layer | Effect |
| --- | --- |
| `/plainhand:setup` | empties Claude Code's commit and PR attribution, checks your git identity, excludes `CLAUDE.md` and `.claude/` locally, installs git hooks |
| Claude Code hook | blocks commit, push and PR commands carrying an AI identity or attribution; checks the commit afterwards |
| `commit-msg` | strips AI trailers, signature lines and robot emoji, including from commits made outside Claude |
| `pre-push` | rejects AI authors, committers, attribution and `claude/` branches |
| skill | code, comment and commit style that follows the repository |
| `/plainhand:audit` | read-only report of what slipped through |

Human `Co-Authored-By` trailers are kept.

## Examples

- `/plainhand:setup` checks your identity, then configures the current repository.
- "Commit this change" gives a commit in your name, in the repository's message format, with no trailers.
- `/plainhand:audit 20` lists attribution in the last 20 commits and comment noise in changed files.

## What it runs and changes

Everything is POSIX shell in `scripts/`. Nothing is downloaded and nothing is sent over the network.

- Around every Bash call Claude makes, `guard-commit.sh` reads the command. It acts only on `git commit`, `git push` and `gh pr`, and can block them.
- Setup writes the `attribution` key in the Claude Code settings file you choose, lines in `.git/info/exclude`, the hooks in `.git/plainhand-hooks`, and `core.hooksPath` and `plainhand.previousHooks` in the repository's git config. If your identity is missing or wrong, it sets the one you give.
- The `commit-msg` hook edits your commit messages.

See [PRIVACY.md](PRIVACY.md).

## Git hooks

They live in `.git/plainhand-hooks`, and `core.hooksPath` points there. Existing hooks run first. Run setup again if you add a hook, move the repository, or a hook manager such as husky resets `core.hooksPath`.

To uninstall: `git config --unset core.hooksPath`, or set it back to the value of `git config plainhand.previousHooks` if there is one.

## Limits

- `ai` and `bot` match as whole words, so people really named Claude, Ai or Bot are rejected. Set your own pattern: `git config plainhand.identityPattern '\[bot\]|anthropic'`.
- The command guard reads the command line. Messages passed by file (`-F`, `--body-file`) are caught for commits by `commit-msg`, but not for PR bodies.
- `git push --no-verify` and `git commit --no-verify` skip git hooks.
- The comment checks in the audit are heuristics.

## Troubleshooting

- A push is rejected: the output lists the commits and how to fix them. Commits already on any remote are not checked.
- Hooks do not run: check `git config core.hooksPath`, then run setup again.
- Attribution still appears: run `/plainhand:audit`, and check that another settings file does not override `attribution`.

Report bugs and security problems at https://github.com/pouya1364/plainhand/issues.

## Disclosure rules

Some employers, universities and open-source projects require disclosing AI assistance, and some forbid using it. You are responsible for following the rules that apply to you. This plugin is not a way around them.

The hooks remove attribution text. They do not make code undetectable.

## Cleaning up old history

Past commits and pushed PRs stay as they are until you change them. For a few commits use `git rebase -i`; for many, `git filter-repo` with a mailmap and a message callback. Rewriting pushed history needs a force push and coordination with everyone who has the branch.

## Test

```
sh tests/test.sh
```
