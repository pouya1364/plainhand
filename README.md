# plainhand

A Claude Code plugin that keeps AI-assisted code and commits in your own name and style.

## Install

```
claude plugin marketplace add /path/to/plainhand
claude plugin install plainhand@plainhand
```

Or try it for one session: `claude --plugin-dir /path/to/plainhand`. Then run `/plainhand:setup` in each repository.

## What it does

| Layer | Effect |
| --- | --- |
| `/plainhand:setup` | empties Claude Code's commit and PR attribution, checks your git identity, excludes `CLAUDE.md` and `.claude/` locally, installs git hooks |
| Claude Code hook | blocks commit, push and PR commands carrying an AI identity or attribution; checks the commit afterwards |
| `commit-msg` | strips AI trailers and signature lines, including from commits made outside Claude |
| `pre-push` | rejects AI authors, committers, attribution and `claude/` branches |
| skill | code, comment and commit style that follows the repository |
| `/plainhand:audit` | read-only report of what slipped through |

Human `Co-Authored-By` trailers are kept.

## Git hooks

They live in `.git/plainhand-hooks`, and `core.hooksPath` points there. Existing hooks run first. Run setup again if you add a hook, move the repository, or a hook manager such as husky resets `core.hooksPath`.

To uninstall: `git config --unset core.hooksPath`, or set it back to the value of `git config plainhand.previousHooks` if there is one.

## Limits

- `ai` and `bot` match as whole words. A person really named Claude, or an address at anthropic.com, is rejected; edit `scripts/patterns.sh` and run setup again.
- The command guard reads the command line. Messages passed by file (`-F`, `--body-file`) are caught for commits by `commit-msg`, but not for PR bodies.
- `git push --no-verify` and `git commit --no-verify` skip git hooks.
- The comment checks in the audit are heuristics.

## Disclosure rules

Some employers, universities and open-source projects require disclosing AI assistance, and some forbid using it. You are responsible for following the rules that apply to you. This plugin is not a way around them.

Hooks reduce fingerprints. They do not make code undetectable.

## Cleaning up old history

Past commits and pushed PRs stay as they are until you change them. For a few commits use `git rebase -i`; for many, `git filter-repo` with a mailmap and a message callback. Rewriting pushed history needs a force push and coordination with everyone who has the branch.

## Test

```
sh tests/test.sh
```
