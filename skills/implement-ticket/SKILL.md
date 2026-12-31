---
name: implement-ticket
description: Implement a ticket while its owner is away. Use when a message tells you to work a ticket with this skill.
---

# Implement a ticket

Read `../implement/SKILL.md`, relative to this skill's directory, and follow it for the ticket. Read it as a file, because agents can't invoke that skill. If it isn't there, say that `implement` must be installed beside this skill, and stop.

The owner isn't there to answer, so these stand in for their answers to the skills it calls:

- **Seams for `tdd`:** use the ones the ticket names, otherwise the highest existing ones that show its acceptance criteria. This is the confirmation `tdd` asks for. List the seams in the pull request, with the reason for each one the ticket didn't name.
- **Fixed point and spec for `code-review`:** the remote's default branch, and the ticket. Fix each finding, or say in the pull request why not.
- **A decision the ticket doesn't settle:** ask it on the ticket and hand the ticket back, as the issue tracker's rules say.
