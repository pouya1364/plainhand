# plainhand

A Claude Code plugin that keeps AI-assisted code and commits in your own name and style. It turns off Claude attribution in commits and pull requests, and asks Claude to follow your repository's conventions.

The plugin is Markdown only. It ships no scripts, hooks or servers.

## What it does

| Part | Effect |
| --- | --- |
| `/plainhand:setup` | checks your git identity, empties Claude Code's commit and PR attribution setting, excludes `CLAUDE.md` and `.claude/` locally |
| `/plainhand:audit` | read-only report of attribution in recent commits, comment noise in changed files, tracked tooling files and `claude/` branches |
| skill | code, comment, commit and branch style that follows the repository |

## Examples

- `/plainhand:setup` checks your identity, then configures the current repository.
- "Commit this change" gives a commit in your name, in the repository's message format, with no trailers.
- `/plainhand:audit 20` checks the last 20 commits and your changed files.

## What it changes

Only setup changes anything, through Claude and with your usual permission prompts: the `attribution` key in the Claude Code settings file you choose, lines in `.git/info/exclude`, and your git name and email if they are missing or wrong.

To undo it, remove the `attribution` key and those exclude lines. See [PRIVACY.md](PRIVACY.md).

## Limits

- The skill and audit are instructions to Claude. Nothing blocks a commit or push, so review before you push.
- Commits made outside Claude Code are not changed.
- Past commits and pushed PRs stay as they are until you change them. For a few commits use `git rebase -i`; for many, `git filter-repo`. Rewriting pushed history needs a force push and coordination with everyone who has the branch.

## Troubleshooting

If attribution still appears, check that another settings file does not override `attribution`, then run `/plainhand:audit`.

Report bugs and security problems at https://github.com/pouya1364/plainhand/issues.

## Disclosure rules

Some employers, universities and open-source projects require disclosing AI assistance, and some forbid using it. You are responsible for following the rules that apply to you. This plugin is not a way around them, and it does not make code undetectable.
