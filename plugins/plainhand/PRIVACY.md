# Privacy policy

Effective 16 December 2026. Applies to the plainhand plugin for Claude Code.

## Summary

plainhand is a set of Markdown instructions. It has no server, account, analytics or telemetry, and its author receives no data from your use of it.

## What Claude reads when you use it

- your git name and email, during setup
- commit messages, authors and committers, changed files and tracked file names, during an audit
- nearby files and recent commit messages, when matching your repository's style

This becomes part of your Claude Code session and goes to your model provider, normally Anthropic, under the terms and privacy policy you have with them. plainhand adds no other recipient. Commits can contain the names and emails of other contributors, which are handled the same way.

## What it stores

Setup writes settings on your machine: the `attribution` key in the settings file you choose, lines in `.git/info/exclude`, and your git name and email if you give new ones. They stay until you remove them. The plugin keeps no logs.

## Changes and contact

Changes are published in this file, with their history in git. Questions: https://github.com/pouya1364/plainhand/issues. Issues are public, so leave out personal data.
