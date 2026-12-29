# MiniMax Code Integration

[MiniMax Code](https://code.minimax.io) (`mcode`) discovers Agent-Skills
`SKILL.md` files. Each agency agent is prefixed with `agency-` and installed
as a skill you can use with `/agency-<slug>`.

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

If you set `MINIMAX_DATA_DIR` for MiniMax Code, set it for the installer too.
Skills go into its `skills/` folder. `MAVIS_DATA_DIR` is used when
`MINIMAX_DATA_DIR` is unset. For a profile named `work`, use
`MINIMAX_DATA_DIR=~/.minimax-work`.

If an older `~/.mavis` folder still holds your data and `~/.minimax` is empty,
the installer stops. Open the MiniMax Code desktop app once so it can move your
data, then install again. If you only use the command line, add
`--path ~/.minimax/skills`. That skips the check, so if you do need the old
sessions, make sure the app has moved them first.

`--link` copies files for this tool, because MiniMax Code doesn't load linked
skill files. After updating agents, run `./scripts/convert.sh --tool mcode` and
install again.

To install into a project, use `--path`:

```bash
cd /your/project && /path/to/agency-agents/scripts/install.sh --tool mcode --path .minimax/skills
```

## Install fewer agents

MiniMax Code gives the model the name of every enabled skill, but limits how
much room their descriptions take. With the full roster, most agents are listed
by name only. Your own skills and MiniMax Code's built-in ones can lose their
descriptions too, most of all in the first week. The model then has less to go
on when it picks a skill itself. Installing only the divisions you use avoids
most of this:

```bash
./scripts/install.sh --tool mcode --division engineering
```

This doesn't remove skills you've already installed.

## Activate

Type `/` and the agent's name. `/skills` lists every skill and lets you turn
each one on or off:

```
/agency-frontend-developer review this React component
```
