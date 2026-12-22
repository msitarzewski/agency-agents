# MiniMax Code Integration

[MiniMax Code](https://code.minimax.io) (`mcode`) discovers Agent-Skills
`SKILL.md` files. Each agency agent is prefixed with `agency-` and installed
as a skill MiniMax Code can invoke with `/agency-<slug>` or from `/skills`.

The generated files come from `scripts/convert.sh --tool mcode`, which writes
one `agency-<slug>/SKILL.md` per agency agent into `integrations/mcode/`.
Those generated files are not committed (see `.gitignore`); regenerate them
locally.

## Generate

From the repository root:

```bash
./scripts/convert.sh --tool mcode
```

## Install

User-wide, into `${MINIMAX_DATA_DIR:-~/.minimax}/skills/`:

```bash
./scripts/install.sh --tool mcode
```

`MINIMAX_DATA_DIR` is MiniMax Code's official data-root override. `MAVIS_DATA_DIR`
is honored as a fallback when `MINIMAX_DATA_DIR` is unset. Use `--path` to
install into a project:

```bash
cd /your/project && /path/to/agency-agents/scripts/install.sh --tool mcode --path .minimax/skills
```

Use `--division` / `--agent` to install a subset.

## Activate

In MiniMax Code, list skills with `/skills` or invoke one directly:

```
/agency-frontend-developer review this React component
```
