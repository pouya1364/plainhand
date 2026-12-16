# Privacy policy

Effective 16 December 2026. Applies to the plainhand plugin for Claude Code.

## Summary

plainhand has no server, account, analytics or telemetry. Its scripts make no network requests, and its author receives no data from your use of it.

## What it reads, on your machine

- the Bash commands Claude is about to run or has run, to find commit, push and pull request commands
- your git name and email
- commit messages, authors and committers
- the contents of changed files and the names of tracked files, when you run the audit

## What it stores

- settings in the Claude Code settings file you choose and in the repository's git config
- git hooks in `.git/plainhand-hooks` and exclude lines in `.git/info/exclude`

These stay until you remove them; the README explains how to uninstall the hooks. Temporary files are deleted when each script ends. No logs are kept.

## What Claude sees

Setup, the audit and blocked commands print results into your Claude Code session, including your git name and email, commit hashes and file names. Like the rest of the session, that text goes to your model provider, normally Anthropic, under the terms and privacy policy you have with them. plainhand adds no other recipient.

## Other people

Commits can contain the names and emails of other contributors. plainhand checks them locally in the same way.

## Changes and contact

Changes are published in this file, with their history in git. Questions: https://github.com/pouya1364/plainhand/issues. Issues are public, so leave out personal data.
