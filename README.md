# Jan-Erik Lysander's Agent Skills

Reusable, agent-agnostic skills for software engineering work.

The skills are intentionally not tied to a specific coding-agent harness. Skill source lives in plain Markdown under `skills/<name>/`, with minimal frontmatter and bundled resources next to the skill that uses them.

## Skills

### coding-standards

[`skills/coding-standards`](skills/coding-standards/SKILL.md) holds the judgement rules shared across repositories, one file per topic. The topics are [readability](skills/coding-standards/readability.md), [types](skills/coding-standards/types.md) and [tests](skills/coding-standards/tests.md).

### docs

[`skills/docs`](skills/docs/SKILL.md) helps agents create and improve technical documentation.

It includes:

- A documentation workflow for clarifying audience, scope, purpose, location, implementation details, and usage context
- Diátaxis guidance for tutorials, how-to guides, reference docs, and explanations
- Templates for READMEs, quickstarts, how-to guides, API reference, ADRs, RFCs, migration guides, and runbooks
- Tone, voice, and code example guidance
- A bundled Markdown lint script using markdownlint and Vale

### implement-ticket

[`skills/implement-ticket`](skills/implement-ticket/SKILL.md) lets an agent work a ticket while its owner is away. It follows Matt Pocock's `implement` skill and answers the questions that `tdd` and `code-review` would otherwise ask the owner. Install those three from [`mattpocock/skills`](https://github.com/mattpocock/skills) beside it.

## Install

Install the skills you want one by one with the installer, or install all of them as a Claude plugin. Pick one of the two per agent, because using both gives you the same skill twice.

### Individual skills

Run the open agent skills installer:

```bash
npx skills@latest add janeriklysander/skills
```

The installer opens an interactive wizard where you can choose:

- which skills to install
- which agent or agents to install them for
- whether to install into the current project or globally
- whether to symlink or copy the skill files

For scripted installs, pass the choices as flags:

```bash
npx skills@latest add janeriklysander/skills --skill docs --agent pi --yes
```

To install globally instead of into the current project:

```bash
npx skills@latest add janeriklysander/skills --skill docs --global --yes
```

### Claude plugin

In Claude Desktop or on claude.ai:

1. Open **Plugins**, or **Customize > Plugins** if your sidebar shows **Customize**.
2. Select **Add > Add marketplace** and enter `janeriklysander/skills`.
3. Add **janeriklysander-skills** from the list.

The skills are then available in chat, Cowork, and Claude Code wherever you use the same account. See [Claude's plugin documentation](https://claude.com/docs/plugins/overview) for more.

To install it from the Claude Code command line instead:

```bash
claude plugin marketplace add janeriklysander/skills
claude plugin install janeriklysander-skills@janeriklysander
```

## Updating

### Update individual skills

Update installed skills with:

```bash
npx skills@latest update
```

The update command checks installed skills and pulls newer versions from their source repositories.

For unattended updates, run the same command from your scheduler of choice, such as cron, launchd, or a scheduled CI job:

```bash
npx skills@latest update --yes
```

Use unattended updates only if you are comfortable accepting skill prompt changes automatically. For project-local skills shared with a team, prefer a scheduled pull request that runs `npx skills@latest update --yes` and lets the team review the diff.

### Update the plugin

In Claude Desktop, open **Add > Manage marketplaces** on the Plugins page. Select **Check for updates** on the marketplace, or turn on **Sync automatically**. In Claude Code, run:

```bash
claude plugin marketplace update janeriklysander
claude plugin update janeriklysander-skills@janeriklysander
```

## Manual usage

Point your agent at [`skills/docs/SKILL.md`](skills/docs/SKILL.md), or copy the full `skills/docs` directory into your agent's skill directory.

The full directory matters because the skill references its bundled guides, templates, and linting script:

```text
skills/docs/
  SKILL.md
  guides/
  templates/
  scripts/
```

## Linting

The docs skill requires documentation to be linted before delivery:

```bash
bash skills/docs/scripts/lint-docs.sh <file-or-directory>
```

The script runs markdownlint through `npx` and runs Vale when it is installed. Node.js is required for markdownlint. Vale is optional but recommended for prose checks.

## Skill format

Skills use minimal YAML frontmatter:

```yaml
---
name: docs
description: Create and improve technical documentation...
---
```

Do not add harness-specific fields, environment variables, manifests, tool permissions, or install instructions to skill source files. The Claude plugin manifests live apart from them, in `.claude-plugin/`.

## License

[MIT](LICENSE)
