# AGENTS.md

Guidance for coding agents working in this repository.

## What this repo is

This is an agent-agnostic skills repository. It contains reusable Markdown skills under `skills/<name>/`.

## Repository layout

```text
.claude-plugin/
  marketplace.json
  plugin.json
scripts/
  check.sh
skills/
  docs/
    SKILL.md
    guides/
    templates/
    scripts/
      lint-docs.sh
tests/
  check.bats
```

## Skill format

Skills use minimal YAML frontmatter:

```yaml
---
name: docs
description: Create and improve technical documentation...
---
```

Keep skill source harness-agnostic:

- Keep plugin and marketplace manifests in `.claude-plugin/`, never beside a skill.
- Do not add tool permission fields.
- Do not add agent-specific environment variables.
- Do not add agent-specific install commands.
- Keep bundled resources beside the skill that uses them.

## Token efficiency

- Keep skill instructions concise and free of duplicated guidance.
- Put only the common path in `SKILL.md`; link conditional or exceptional reference material for progressive disclosure.
- Keep model-invoked descriptions to the distinct triggers needed for invocation; use user-invoked skills when autonomous invocation is unnecessary.
- Prefer a bundled deterministic script for skill work that can be reliably reduced to one; have the skill consume its compact output instead of rediscovering the result.

## Checks

Work is done when this passes:

```bash
bash scripts/check.sh
```

CI runs the same command as the `checks` job on every pull request. The script needs Node.js, [uv](https://docs.astral.sh/uv/), and `jq`. Name one or more checks to run only those, such as `bash scripts/check.sh links`.

- A suppressed finding names its rule and gives a reason.
- `skills/message/VOICE.md` is a copy of the one in `user-tone-of-voice`, because Claude's apps don't accept symlinks in a plugin. Change both together.
- When you change anything in `skills/`, raise the `version` in both files in `.claude-plugin/`. Installed plugins only update when it changes. List a new skill in `plugin.json`.
- Vale checks prose and never blocks a merge. Where it is installed, run it with `bash skills/docs/scripts/lint-docs.sh <file-or-directory>`.

## Working rules

- Make small, focused changes.
- Preserve relative links when moving skill resources.
- Prefer repo-relative paths in examples.
- Check for harness-specific leftovers before finishing.
