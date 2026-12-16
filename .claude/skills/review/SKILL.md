---
name: review
description: Review the current changes against this project's rules (layers, screen anatomy, cubits, data, l10n, RTL, accessibility, security, tests) and report prioritized findings with file:line and concrete fixes. Use before a commit, after a feature, or when asked for a review.
argument-hint: "[path or git range; default: uncommitted changes]"
context: fork
agent: code-reviewer
---

Review: $ARGUMENTS
When no target is given, review all uncommitted changes
(`git status --short` and `git diff HEAD`, plus untracked files).

1. Run `make check`. Its failures are the first findings.
2. Read `CLAUDE.md` and the `.claude/rules/` files that cover the changed
   paths. Read every changed file in full, not only the diff.
3. Go through the checklist in your instructions; report only real
   problems, each with a concrete fix.
