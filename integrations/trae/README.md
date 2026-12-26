# Trae Integration

Installs the full Agency roster as [Trae](https://www.trae.ai) skills. Each
agent is prefixed with `agency-` to avoid conflicts with your own skills.

## Install

```bash
./scripts/install.sh --tool trae
```

This copies files from `integrations/trae/` to `~/.trae/skills/` (user-wide).
Trae CN keeps its user skills in `~/.trae-cn/skills/`; the installer uses that
directory when `~/.trae-cn` exists and `~/.trae` does not.

For project-scoped skills, run the installer from your project root:

```bash
TRAE_SKILLS_DIR=.trae/skills ./scripts/install.sh --tool trae
```

`TRAE_SKILLS_DIR` (or `--path`) overrides the destination in every case.

## Use a Skill

Trae loads skills from the directories below. Ask for one by name in chat:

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
./scripts/convert.sh --tool trae
```

## File Format

Each skill is a directory holding a `SKILL.md` file with the standard
Agent-Skills frontmatter (`name` and `description`) and the agent persona as
the body:

```markdown
---
name: 'agency-frontend-developer'
description: 'Expert frontend developer specializing in modern web technologies, React/Vue/Angular frameworks, UI implementation, and performance optimization'
---
...agent body...
```

This is byte-identical to the Antigravity, Osaurus and DeepSeek Harness skill
output (`skill-md` format), so the Agency Agents app renders it natively.

## Skill Directories Read by Trae

| Scope | Trae | Trae CN |
|---|---|---|
| project | `<project>/.trae/skills` | `<project>/.trae/skills` |
| user | `~/.trae/skills` | `~/.trae-cn/skills` |
