# Pi Integration

Installs the full Agency roster as [Pi](https://github.com/badlogic/pi-mono)
skills. Each agent is prefixed with `agency-` to avoid conflicts with skills
you already have.

## Install

```bash
./scripts/install.sh --tool pi
```

This copies files from `integrations/pi/` to `~/.agents/skills/` (user-wide).
For project-scoped skills, run the installer from your project root with
`PI_SKILLS_DIR=.agents/skills` — Pi reads `<project>/.agents/skills/`
automatically (discovered from the working directory up to the repo root).

> Pi implements the Agent Skills specification, so skills there are
> user- and model-invocable by default. No config file to edit.

## Activate a Skill

In Pi, activate an agent with its skill command or by name in conversation:

```
/skill:agency-frontend-developer review this React component
```

or:

```
Use the agency-frontend-developer skill to review this component.
```

Available slugs follow the pattern `agency-<agent-name>`, e.g.:
- `agency-frontend-developer`
- `agency-backend-architect`
- `agency-reality-checker`
- `agency-growth-hacker`

## Regenerate

After modifying agents, regenerate the skill files:

```bash
./scripts/convert.sh --tool pi
```

## File Format

Each skill is a `SKILL.md` file with the standard Agent-Skills frontmatter
(required `name` and `description`, strict kebab-case name) and the agent
persona as the body:

```markdown
---
name: 'agency-frontend-developer'
description: 'Expert frontend developer specializing in modern web technologies, React/Vue/Angular frameworks, UI implementation, and performance optimization'
---
...agent body...
```

This is byte-identical to the Antigravity, Osaurus, and DeepSeek Harness
skill output (`skill-md` format), so the Agency Agents app renders it
natively.

## Skill Roots Scanned by Pi

| Scope | Path |
|---|---|
| user | `~/.agents/skills` (default install) |
| project | `<project>/.agents/skills` (discovered up to the repo root) |

Project skills shadow user skills of the same name, so a project install
overrides the user-wide one for that project.