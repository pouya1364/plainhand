---
description: Report AI attribution and comment noise in recent commits, changed files, tracked files and branches
argument-hint: "[number-of-commits]"
---

Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/audit.sh" $ARGUMENTS` (default: last 50 commits). Exit status 1 means findings, 2 means the audit could not run.

Show the result as a table with file, line, issue and fix. Comment checks are heuristics: open each flagged line and drop false positives, saying how many you dropped.

This command is read-only. Do not edit files or rewrite history unless the developer asks afterwards.
