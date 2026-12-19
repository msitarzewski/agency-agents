# Qoder Integration

Installs the full Agency roster as Qoder CLI skills. Each agent is prefixed
with `agency-` to avoid conflicts with built-in skills.

## Install

```bash
./scripts/convert.sh --tool qoder
./scripts/install.sh --tool qoder
```

This copies `integrations/qoder/agency-<slug>/SKILL.md` to
`~/.qoder/skills/` (user-wide). For project-scoped skills, run the installer
from your project root with `QODER_SKILLS_DIR=.qoder/skills` — this override
wins over the default, and Qoder reads `<project>/.qoder/skills/` automatically.

## Activate a Skill

Activate an agent by its slash command or by name in conversation:

```
/agency-frontend-developer review this React component
```

## Format

Each skill is a directory named for the skill containing a `SKILL.md` with
`name` + `description` YAML frontmatter and the persona as the instruction
body — the standard Agent-Skills shape, byte-identical to the osaurus/dsh
output.
