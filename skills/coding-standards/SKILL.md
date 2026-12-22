---
name: coding-standards
description: Coding standards shared across repositories. Use when writing, changing or reviewing code or tests.
---

# Coding standards

Judgement rules that no linter can check. The repository's own standards add to these and win where the two differ.

## Topics

Read each topic that matches the files you touch or review:

- **Tests:** [tests.md](tests.md)

## Scope

Hold every file you touch, or every file in the diff under review, against each rule in its topics.

Fix an issue that was there before your change in the same pull request when any of these is true:

- It is in a file you already touch.
- The fix has a small blast radius.
- The fix makes sense as part of the change.

File a follow-up ticket for every other one.
