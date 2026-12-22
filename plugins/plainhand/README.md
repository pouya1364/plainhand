# plainhand

A plugin for Claude Code and Codex that keeps AI-assisted code and commits in your own name and style. It asks the agent to leave its attribution out of commits and pull requests, and to follow your repository's conventions.

The plugin is a set of Markdown instructions and contains no programs.

## Install

Claude Code:

    /plugin install plainhand --marketplace pouya1364/plainhand

Codex:

    codex plugin marketplace add pouya1364/plainhand
    codex plugin add plainhand@plainhand

## What it does

| Part | Effect |
| --- | --- |
| `/plainhand:setup` | checks the git name and email for this repository, and reviews its commit and branch conventions with you |
| `/plainhand:audit` | read-only report of attribution in recent commits, comment noise in changed files, and "claude/" branches |
| skill | code, comment, commit and branch style that follows the repository |

## Examples

- `/plainhand:setup` shows whose name your commits will carry, and asks you to confirm it.
- "Commit this change" gives a commit in your name, in the repository's message format, with no AI attribution.
- `/plainhand:audit 20` checks the last 20 commits and your changed files.

## What it changes

Setup changes one thing, and only if you ask for it: the git name and email of the current repository, when they are missing or wrong. The audit changes nothing.

Your coding agent may also have its own attribution setting for commits and pull requests. The plugin points it out but does not change it.

See the [privacy policy](PRIVACY.md).

## Limits

- The skill and audit are instructions to the agent. Nothing blocks a commit or push, so review before you push.
- Commits made outside the agent are not changed.
- Past commits and pull requests stay as they are until you change them. Rewriting pushed history needs coordination with everyone who has the branch.

## Troubleshooting

If attribution still appears, turn off your coding agent's attribution setting, then run `/plainhand:audit`.

Report bugs and security problems on the [issue tracker](https://github.com/pouya1364/plainhand/issues).

## Disclosure rules

Some employers, universities and open-source projects require disclosing AI assistance, and some forbid using it. You are responsible for following the rules that apply to you. This plugin is not a way around them, and it does not make code undetectable.
