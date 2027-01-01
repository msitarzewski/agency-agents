#!/usr/bin/env bash
#
# test-install.sh — regression tests for scripts/install.sh.
#
# install.sh is the largest script in the repo and every install bug so far has
# been a silent one: agents land in the wrong directory, a path with a space is
# split into two, a filter installs everything. These tests pin the observable
# contract — where files land and how many — so those regressions fail loudly.
#
# Design constraints (same as the rest of scripts/):
#   * bash 3.2 + BSD userland, no jq, no GNU-only flags.
#   * Never touches the real $HOME. Every case runs with HOME set to a fresh
#     sandbox, so a broken default path writes into the sandbox, not your config.
#   * Source-tool cases use claude-code/copilot directly; focused Codex and DSH
#     cases exercise auto-conversion before installing into their sandboxes.
#
# Usage: ./scripts/test-install.sh [-v]
#   -v  echo the installer's own output for failing cases

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALL="$SCRIPT_DIR/install.sh"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

# Exercise the real terminal primitives on private PTYs. A signal must restore
# terminal modes and stop the wizard, rather than merely removing its traps.
python3 - "$SCRIPT_DIR/lib.sh" <<'PY'
import os
import pty
import select
import signal
import subprocess
import sys
import termios
import time

for signum, expected in ((signal.SIGINT, 130), (signal.SIGTERM, 143)):
    master, slave = pty.openpty()
    saved = termios.tcgetattr(slave)
    child = subprocess.Popen(
        ['bash', '-c', '. "$1"; tui_begin; printf READY; while :; do sleep 0.05; done',
         'bash', sys.argv[1]], stdin=slave, stdout=slave, stderr=slave,
        env={k: v for k, v in os.environ.items() if k != 'AGENCY_TUI_FORCE'},
    )
    try:
        output = b''
        deadline = time.monotonic() + 5
        while b'READY' not in output and time.monotonic() < deadline:
            if select.select([master], [], [], 0.1)[0]:
                output += os.read(master, 4096)
        assert b'READY' in output, 'terminal test did not start'
        os.kill(child.pid, signum)
        try:
            status = child.wait(timeout=2)
        except subprocess.TimeoutExpired:
            raise AssertionError(f'TUI remained running after signal {signum}')
        assert status == expected, (signum, status)
        restored = termios.tcgetattr(slave)
        # BSD stty may set transient PENDIN while restoring pending input.
        # Check the modes tui_begin changed, rather than that OS bookkeeping.
        mask = termios.ECHO | termios.ICANON
        assert restored[3] & mask == saved[3] & mask, 'terminal modes not restored'
        for index in (termios.VMIN, termios.VTIME):
            assert restored[6][index] == saved[6][index], 'read timing not restored'
    finally:
        if child.poll() is None:
            child.kill()
            child.wait()
        termios.tcsetattr(slave, termios.TCSANOW, saved)
        os.close(slave)
        os.close(master)
print('PASS: terminal signals restore modes and terminate the wizard')
PY
[[ $? -eq 0 ]] || exit 1

VERBOSE=false
[[ "${1:-}" == "-v" ]] && VERBOSE=true

passed=0
failed=0
xfailed=0
SANDBOX_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/agency-install-tests.XXXXXX")"
trap 'rm -rf "$SANDBOX_ROOT"' EXIT

pass() { printf '  ok   %s\n' "$1"; passed=$((passed + 1)); }
fail() {
  printf '  FAIL %s\n' "$1"
  [[ -n "${2:-}" ]] && printf '       %s\n' "$2"
  failed=$((failed + 1))
}

# assert_eq <expected> <actual> <label>
assert_eq() {
  if [[ "$1" == "$2" ]]; then pass "$3"; else fail "$3" "expected '$1', got '$2'"; fi
}

# xfail_eq <expected> <actual> <label> <tracking> — a case that is known to fail
# until a specific fix lands. It never turns the suite red: a mismatch is the
# documented status quo today, and a match means the fix landed and the case
# should be promoted to a plain assert_eq (one-word edit).
xfail_eq() {
  if [[ "$1" == "$2" ]]; then
    pass "$3"
    printf '       ^ %s appears to have landed — promote this case to assert_eq\n' "$4"
  else
    printf '  xfail %s\n' "$3"
    printf '       expected '\''%s'\'', got '\''%s'\'' — fixed by %s\n' "$1" "$2" "$4"
    xfailed=$((xfailed + 1))
  fi
}

# sandbox <name> — fresh HOME for one case; echoes its path.
sandbox() {
  local d="$SANDBOX_ROOT/$1"
  rm -rf "$d"; mkdir -p "$d"
  printf '%s' "$d"
}

# run_install <home> [args...] — run the installer with an isolated HOME.
# Captures stdout+stderr in RUN_OUT and the exit status in RUN_STATUS.
run_install() {
  local home="$1"; shift
  RUN_OUT="$(HOME="$home" "$INSTALL" --no-interactive "$@" 2>&1)"
  RUN_STATUS=$?
  $VERBOSE && printf '%s\n' "$RUN_OUT"
  return 0
}

# count_md <dir> — .md files directly in <dir> (0 when the dir does not exist).
count_md() {
  [[ -d "$1" ]] || { printf '0'; return; }
  find "$1" -maxdepth 1 -name '*.md' -type f | wc -l | tr -d ' '
}

# ---------------------------------------------------------------------------
# Expected values, derived from the repo the same way install.sh derives them
# (divisions.json -> directories -> files with frontmatter), never hardcoded.
# ---------------------------------------------------------------------------
divisions_from_json() {
  awk '/"divisions"[[:space:]]*:[[:space:]]*\{/{f=1; next} f' "$REPO_ROOT/divisions.json" \
    | grep -oE '^[[:space:]]*"[a-z0-9-]+"[[:space:]]*:' \
    | sed -E 's/[[:space:]]*"([a-z0-9-]+)"[[:space:]]*:/\1/'
}

ALL_DIVISIONS=()
while IFS= read -r _d; do [[ -n "$_d" ]] && ALL_DIVISIONS+=("$_d"); done < <(divisions_from_json)

agent_files_in() {
  local d="$REPO_ROOT/$1" f
  [[ -d "$d" ]] || return 0
  while IFS= read -r f; do is_agent_file "$f" && printf '%s\n' "$f"; done \
    < <(find "$d" -name "*.md" -type f | sort)
}

TOTAL_AGENTS=0
for _div in "${ALL_DIVISIONS[@]}"; do
  TOTAL_AGENTS=$(( TOTAL_AGENTS + $(agent_files_in "$_div" | wc -l | tr -d ' ') ))
done
ENG_AGENTS=$(agent_files_in engineering | wc -l | tr -d ' ')
# `awk NR==1` rather than `head -1`: head exits at the first line and the
# still-writing function dies on SIGPIPE, which prints a spurious error.
FIRST_ENG_FILE="$(agent_files_in engineering | awk 'NR==1')"
FIRST_ENG_SLUG="$(agent_slug "$FIRST_ENG_FILE")"

echo "Testing $INSTALL"
echo "  repo: $REPO_ROOT"
echo "  ${#ALL_DIVISIONS[@]} divisions, $TOTAL_AGENTS agents (engineering: $ENG_AGENTS)"
echo ""

# ---------------------------------------------------------------------------
# 1. Help and listings
# ---------------------------------------------------------------------------
echo "help + listings"

home="$(sandbox help)"
RUN_OUT="$(HOME="$home" "$INSTALL" --help 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "--help exits 0"
case "$RUN_OUT" in *"Usage:"*) pass "--help prints usage" ;; *) fail "--help prints usage" ;; esac

home="$(sandbox list-teams)"
run_install "$home" --list teams
assert_eq 0 "$RUN_STATUS" "--list teams exits 0"
missing=""
for _div in "${ALL_DIVISIONS[@]}"; do
  case "$RUN_OUT" in *"$_div"*) ;; *) missing="$missing $_div" ;; esac
done
assert_eq "" "$missing" "--list teams names every division in divisions.json"

home="$(sandbox list-agents)"
run_install "$home" --list agents
listed=$(printf '%s\n' "$RUN_OUT" | grep -c "$FIRST_ENG_SLUG")
[[ "$listed" -ge 1 ]] && pass "--list agents includes $FIRST_ENG_SLUG" \
  || fail "--list agents includes $FIRST_ENG_SLUG"

# ---------------------------------------------------------------------------
# 2. --dry-run writes nothing
# ---------------------------------------------------------------------------
echo ""
echo "dry-run"

home="$(sandbox dry-run)"
run_install "$home" --tool claude-code --dry-run
assert_eq 0 "$RUN_STATUS" "--dry-run exits 0"
assert_eq 0 "$(find "$home" -type f | wc -l | tr -d ' ')" "--dry-run creates no files"

# ---------------------------------------------------------------------------
# 3. Default destination + --path override
# ---------------------------------------------------------------------------
echo ""
echo "destinations"

home="$(sandbox aider-path)"
project="$home/project"
dest="$home/custom-dir"
mkdir -p "$project"
RUN_OUT="$(cd "$project" && HOME="$home" "$INSTALL" --no-interactive --tool aider --path "$dest" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "Aider --path install exits 0"
[[ -f "$dest/CONVENTIONS.md" ]] && pass "Aider --path installs into the selected directory" \
  || fail "Aider --path installs into the selected directory"
[[ ! -e "$project/CONVENTIONS.md" ]] && pass "Aider --path leaves the project root untouched" \
  || fail "Aider --path leaves the project root untouched"
printf 'My conventions\n' > "$dest/CONVENTIONS.md"
RUN_OUT="$(cd "$project" && HOME="$home" "$INSTALL" --no-interactive --tool aider --path "$dest" 2>&1)"; RUN_STATUS=$?
assert_eq 'My conventions' "$(cat "$dest/CONVENTIONS.md")" "Aider --path preserves an existing conventions file"

home="$(sandbox default-dest)"
run_install "$home" --tool claude-code
assert_eq "$TOTAL_AGENTS" "$(count_md "$home/.claude/agents")" \
  "claude-code installs every agent to \$HOME/.claude/agents"
assert_eq 0 "$(count_md "$home/.claude")" "claude-code writes nothing into the config root"

home="$(sandbox path-override)"
dest="$home/custom-dir"
run_install "$home" --tool claude-code --path "$dest"
assert_eq "$TOTAL_AGENTS" "$(count_md "$dest")" "--path overrides the default destination"
assert_eq 0 "$(count_md "$home/.claude/agents")" "--path leaves the default destination empty"

home="$(sandbox copilot-default)"
run_install "$home" --tool copilot --agent "$FIRST_ENG_SLUG"
assert_eq 1 "$(count_md "$home/.github/agents")" "Copilot defaults to the GitHub agents directory"
assert_eq 1 "$(count_md "$home/.copilot/agents")" "Copilot also installs into the Copilot agents directory by default"

# Env var override, and --path winning over it. COPILOT_AGENT_DIR is used here
# because it unambiguously names the agents directory itself.
home="$(sandbox env-override)"
dest="$home/from-env"
RUN_OUT="$(HOME="$home" COPILOT_AGENT_DIR="$dest" "$INSTALL" --no-interactive --tool copilot 2>&1)"
assert_eq "$TOTAL_AGENTS" "$(count_md "$dest")" "COPILOT_AGENT_DIR overrides the default destination"
assert_eq 0 "$(count_md "$home/.github/agents")" "COPILOT_AGENT_DIR leaves the GitHub default empty"
assert_eq 0 "$(count_md "$home/.copilot/agents")" "COPILOT_AGENT_DIR leaves the Copilot default empty"

home="$(sandbox env-vs-path)"
RUN_OUT="$(HOME="$home" COPILOT_AGENT_DIR="$home/from-env" "$INSTALL" --no-interactive \
  --tool copilot --path "$home/from-flag" 2>&1)"
assert_eq "$TOTAL_AGENTS" "$(count_md "$home/from-flag")" "--path wins over the env var"
assert_eq 0 "$(count_md "$home/from-env")" "env var destination is unused when --path is given"
assert_eq 0 "$(count_md "$home/.github/agents")" "Copilot --path leaves the GitHub default empty"
assert_eq 0 "$(count_md "$home/.copilot/agents")" "Copilot --path leaves the Copilot default empty"

# ---------------------------------------------------------------------------
# 3b. CLAUDE_CONFIG_DIR is the config root, not the agents dir (issue #578)
#
# Claude Code replaces ~/.claude with $CLAUDE_CONFIG_DIR, so agents belong in
# $CLAUDE_CONFIG_DIR/agents — matching the default ${HOME}/.claude/agents.
# Before the fix, resolve_dest returned the variable verbatim and agents
# landed in the config root where Claude Code never loads them; detection
# also missed relocated configs entirely.
# ---------------------------------------------------------------------------
home="$(sandbox claude-config-dir)"
cfg="$home/.config/claude-code"
RUN_OUT="$(HOME="$home" CLAUDE_CONFIG_DIR="$cfg" "$INSTALL" --no-interactive --tool claude-code 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "CLAUDE_CONFIG_DIR install exits 0"
assert_eq "$TOTAL_AGENTS" "$(count_md "$cfg/agents")" "CLAUDE_CONFIG_DIR installs agents into \$CLAUDE_CONFIG_DIR/agents"
assert_eq 0 "$(count_md "$cfg")" "CLAUDE_CONFIG_DIR leaves the config root itself empty"

# Trailing slash and a pre-existing /agents suffix both resolve cleanly.
home="$(sandbox claude-config-dir-slash)"
cfg="$home/.config/claude-code/"
RUN_OUT="$(HOME="$home" CLAUDE_CONFIG_DIR="$cfg" "$INSTALL" --no-interactive --tool claude-code 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "trailing-slash CLAUDE_CONFIG_DIR install exits 0"
assert_eq "$TOTAL_AGENTS" "$(count_md "$home/.config/claude-code/agents")" \
  "a trailing slash on CLAUDE_CONFIG_DIR still resolves to .../agents"

home="$(sandbox claude-config-dir-agents)"
cfg="$home/.config/claude-code/agents"
RUN_OUT="$(HOME="$home" CLAUDE_CONFIG_DIR="$cfg" "$INSTALL" --no-interactive --tool claude-code 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "pre-suffixed CLAUDE_CONFIG_DIR install exits 0"
assert_eq "$TOTAL_AGENTS" "$(count_md "$cfg")" \
  "a CLAUDE_CONFIG_DIR already ending in /agents is used verbatim (no double-nesting)"

# DSH_HOME is DeepSeek Harness's official config root. DSH_SKILLS_DIR remains
# the more specific destination override and therefore wins when both are set.
home="$(sandbox dsh-home)"
dsh_home="$home/custom-dsh"
RUN_OUT="$(HOME="$home" DSH_HOME="$dsh_home" "$INSTALL" --no-interactive \
  --tool dsh --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "DSH_HOME install exits 0"
[[ -f "$dsh_home/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "DSH_HOME installs skills into \$DSH_HOME/skills" \
  || fail "DSH_HOME installs skills into \$DSH_HOME/skills"

home="$(sandbox dsh-detect)"
dsh_home="$home/custom-dsh"
mkdir -p "$dsh_home"
RUN_OUT="$(HOME="$home" DSH_HOME="$dsh_home" "$INSTALL" --no-interactive --dry-run 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "custom DSH_HOME detection exits 0"
tools_line="$(printf '%s\n' "$RUN_OUT" | awk '/^  Tools:/ { print; exit }')"
case " $tools_line " in
  *" dsh "*) pass "custom DSH_HOME is detected without a dsh binary" ;;
  *) fail "custom DSH_HOME is detected without a dsh binary" ;;
esac

home="$(sandbox dsh-skills-dir)"
dsh_home="$home/custom-dsh"
dsh_skills="$home/project/.dsh/skills"
RUN_OUT="$(HOME="$home" DSH_HOME="$dsh_home" DSH_SKILLS_DIR="$dsh_skills" "$INSTALL" \
  --no-interactive --no-convert --tool dsh --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "DSH_SKILLS_DIR install exits 0"
[[ -f "$dsh_skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "DSH_SKILLS_DIR overrides DSH_HOME" \
  || fail "DSH_SKILLS_DIR overrides DSH_HOME"
[[ ! -e "$dsh_home/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "DSH_SKILLS_DIR leaves DSH_HOME unused" \
  || fail "DSH_SKILLS_DIR leaves DSH_HOME unused"

# Trae reads user skills from ~/.trae/skills (Trae CN: ~/.trae-cn/skills) and
# project skills from .trae/skills; TRAE_SKILLS_DIR picks the destination.
home="$(sandbox trae-default)"
mkdir -p "$home/.trae"
RUN_OUT="$(HOME="$home" "$INSTALL" --no-interactive --tool trae --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "Trae install exits 0"
[[ -f "$home/.trae/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "Trae installs skills into ~/.trae/skills" \
  || fail "Trae installs skills into ~/.trae/skills"

home="$(sandbox trae-cn)"
mkdir -p "$home/.trae-cn"
RUN_OUT="$(HOME="$home" "$INSTALL" --no-interactive --dry-run 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "Trae CN detection exits 0"
tools_line="$(printf '%s\n' "$RUN_OUT" | awk '/^  Tools:/ { print; exit }')"
case " $tools_line " in
  *" trae "*) pass "~/.trae-cn alone is detected as Trae" ;;
  *) fail "~/.trae-cn alone is detected as Trae" ;;
esac
RUN_OUT="$(HOME="$home" "$INSTALL" --no-interactive --no-convert --tool trae --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "Trae CN install exits 0"
[[ -f "$home/.trae-cn/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "with only ~/.trae-cn present, Trae installs into ~/.trae-cn/skills" \
  || fail "with only ~/.trae-cn present, Trae installs into ~/.trae-cn/skills"
[[ ! -e "$home/.trae" ]] \
  && pass "Trae CN install does not create ~/.trae" \
  || fail "Trae CN install does not create ~/.trae"

home="$(sandbox trae-skills-dir)"
trae_skills="$home/project/.trae/skills"
mkdir -p "$home/.trae"
RUN_OUT="$(HOME="$home" TRAE_SKILLS_DIR="$trae_skills" "$INSTALL" \
  --no-interactive --no-convert --tool trae --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "TRAE_SKILLS_DIR install exits 0"
[[ -f "$trae_skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "TRAE_SKILLS_DIR installs into the project's .trae/skills" \
  || fail "TRAE_SKILLS_DIR installs into the project's .trae/skills"
[[ ! -e "$home/.trae/skills" ]] \
  && pass "TRAE_SKILLS_DIR leaves ~/.trae/skills untouched" \
  || fail "TRAE_SKILLS_DIR leaves ~/.trae/skills untouched"

# MINIMAX_DATA_DIR is MiniMax Code's official data root. Skills land in
# $MINIMAX_DATA_DIR/skills. --path remains the project-scope override.
home="$(sandbox mcode-default)"
RUN_OUT="$(HOME="$home" "$INSTALL" --no-interactive \
  --tool mcode --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "mcode default install exits 0"
[[ -f "$home/.minimax/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "mcode default install lands in ~/.minimax/skills" \
  || fail "mcode default install lands in ~/.minimax/skills"

home="$(sandbox mcode-data-dir)"
mcode_data="$home/custom-minimax"
RUN_OUT="$(HOME="$home" MINIMAX_DATA_DIR="$mcode_data" "$INSTALL" --no-interactive \
  --no-convert --tool mcode --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "MINIMAX_DATA_DIR install exits 0"
[[ -f "$mcode_data/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "MINIMAX_DATA_DIR installs skills into \$MINIMAX_DATA_DIR/skills" \
  || fail "MINIMAX_DATA_DIR installs skills into \$MINIMAX_DATA_DIR/skills"

home="$(sandbox mcode-detect)"
mcode_data="$home/custom-minimax"
mkdir -p "$mcode_data"
RUN_OUT="$(HOME="$home" MINIMAX_DATA_DIR="$mcode_data" "$INSTALL" --no-interactive --dry-run 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "custom MINIMAX_DATA_DIR detection exits 0"
tools_line="$(printf '%s\n' "$RUN_OUT" | awk '/^  Tools:/ { print; exit }')"
case " $tools_line " in
  *" mcode "*) pass "custom MINIMAX_DATA_DIR is detected without an mcode binary" ;;
  *) fail "custom MINIMAX_DATA_DIR is detected without an mcode binary" ;;
esac

home="$(sandbox mcode-path)"
mcode_data="$home/custom-minimax"
mcode_skills="$home/project/.minimax/skills"
RUN_OUT="$(HOME="$home" MINIMAX_DATA_DIR="$mcode_data" "$INSTALL" \
  --no-interactive --no-convert --tool mcode --agent "$FIRST_ENG_SLUG" \
  --path "$mcode_skills" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "mcode --path install exits 0"
[[ -f "$mcode_skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "mcode --path overrides MINIMAX_DATA_DIR" \
  || fail "mcode --path overrides MINIMAX_DATA_DIR"
[[ ! -e "$mcode_data/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
  && pass "mcode --path leaves MINIMAX_DATA_DIR unused" \
  || fail "mcode --path leaves MINIMAX_DATA_DIR unused"

# MiniMax Code adds skills/ to its data folder even when the folder is itself
# named skills. MAVIS_DATA_DIR is used only when MINIMAX_DATA_DIR is unset.
for var in MINIMAX_DATA_DIR MAVIS_DATA_DIR; do
  home="$(sandbox "mcode-root-$var")"
  RUN_OUT="$(export HOME="$home" "$var=$home/data/skills"; "$INSTALL" --no-interactive \
    --no-convert --tool mcode --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
  assert_eq 0 "$RUN_STATUS" "$var ending in /skills exits 0"
  [[ -f "$home/data/skills/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] \
    && pass "$var ending in /skills still gets its own skills folder" \
    || fail "$var ending in /skills still gets its own skills folder"
done
home="$(sandbox mcode-both-vars)"
RUN_OUT="$(HOME="$home" MINIMAX_DATA_DIR="$home/a" MAVIS_DATA_DIR="$home/b" "$INSTALL" --no-interactive \
  --no-convert --tool mcode --agent "$FIRST_ENG_SLUG" 2>&1)"; RUN_STATUS=$?
[[ "$RUN_STATUS" == 0 && -f "$home/a/skills/agency-$FIRST_ENG_SLUG/SKILL.md" && ! -e "$home/b" ]] \
  && pass "MINIMAX_DATA_DIR wins over MAVIS_DATA_DIR" \
  || fail "MINIMAX_DATA_DIR wins over MAVIS_DATA_DIR"

# The desktop app moves ~/.mavis to ~/.minimax only while ~/.minimax is empty by
# its own rules, so installing first would hide the old sessions.
mcode_legacy() {  # <label> <stop|install> <setup commands> [installer args]
  local label="$1" want="$2" setup="$3" got=install; shift 3
  home="$(sandbox mcode-legacy)"; rm -rf "${home:?}"; mkdir -p "$home"
  ( cd "$home" && eval "$setup" )
  RUN_OUT="$(export HOME="$home"; [[ -n "${DATA_DIR:-}" ]] && { cd "$home" && export MINIMAX_DATA_DIR="$DATA_DIR"; }
    "$INSTALL" --no-interactive --no-convert --tool mcode --agent "$FIRST_ENG_SLUG" "$@" 2>&1)" || got=stop
  [[ -n "$(find "$home" -name 'agency-*' 2>/dev/null)" ]] || got="$got,nothing written"
  [[ "$want" == install ]] || want="stop,nothing written"
  assert_eq "$want" "$got" "MiniMax Code data: $label"
}
old='mkdir -p .mavis; echo x > .mavis/sessions'
mcode_legacy "old data, no new folder" stop "$old"
mcode_legacy "old data, new folder with only an empty workspace" stop "$old; mkdir -p .minimax/workspace"
mcode_legacy "old data, new folder with only a config marker" stop "$old; mkdir .minimax; echo x > .minimax/.config-state.json"
mcode_legacy "old data, new folder with only the app's temporary file" stop "$old; mkdir .minimax; echo x > .minimax/.config-state.json.12.01234567-89ab-cdef-0123-456789abcdef.tmp"
mcode_legacy "old folder is a link to separate data" stop 'mkdir real; echo x > real/sessions; ln -s "$PWD/real" .mavis'
DATA_DIR=.minimax-work mcode_legacy "old data for a named profile" stop 'mkdir .mavis-work; echo x > .mavis-work/sessions'
DATA_DIR="$SANDBOX_ROOT/mcode-legacy/.minimax//." mcode_legacy "same folder written another way" stop "$old"
DATA_DIR=alias mcode_legacy "same folder through a link" stop "$old; mkdir .minimax; ln -s .minimax alias"
DATA_DIR=.minimax/inner mcode_legacy "a folder inside the new one" stop "$old"
DATA_DIR=elsewhere mcode_legacy "an unrelated data folder" install "$old"
mcode_legacy "old folder has only a similarly named file" stop 'mkdir .mavis; echo x > .mavis/.config-state.json.bak'
mcode_legacy "old folder is empty" install 'mkdir .mavis'
mcode_legacy "new folder already in use" install "$old; mkdir .minimax; echo x > .minimax/config.yaml"
mcode_legacy "already moved, old name links to the new folder" install 'mkdir .minimax; echo x > .minimax/sessions; ln -s "$PWD/.minimax" .mavis'
mcode_legacy "old data, but --path given" install "$old" --path "$SANDBOX_ROOT/mcode-legacy/.minimax/skills"

# ---------------------------------------------------------------------------
# 4. Paths with spaces (regression: word-splitting in the install loop)
# ---------------------------------------------------------------------------
echo ""
echo "paths with spaces"

home="$(sandbox 'spaces')"
dest="$home/My Agents/claude code"
run_install "$home" --tool claude-code --path "$dest"
assert_eq "$TOTAL_AGENTS" "$(count_md "$dest")" "installs into a path containing spaces"
assert_eq 0 "$(find "$home" -maxdepth 1 -name 'My' -o -maxdepth 1 -name 'Agents' | wc -l | tr -d ' ')" \
  "a spaced path is not split into separate directories"

# Windsurf's --path is a directory override, just like Aider's. A caller may
# run this from another project, so installing into PWD silently edits the
# wrong project's .windsurfrules.
home="$(sandbox windsurf-path)"
work="$home/current project"
dest="$home/target project/rules"
mkdir -p "$work"
(cd "$work" && HOME="$home" bash "$INSTALL" --no-interactive --tool windsurf --path "$dest" > "$home/windsurf.log" 2>&1)
assert_eq 0 "$?" "Windsurf --path install exits successfully"
[[ -f "$dest/.windsurfrules" ]] \
  && pass "Windsurf --path installs into the requested directory" \
  || fail "Windsurf --path installs into the requested directory"
[[ ! -e "$work/.windsurfrules" ]] \
  && pass "Windsurf --path leaves the current project alone" \
  || fail "Windsurf --path leaves the current project alone"

# ---------------------------------------------------------------------------
# 4b. Parallel workers get their arguments intact (PR #755)
#
# --parallel hands the parent's selection state to child workers. On main that
# happens through a command-shaped string expanded unquoted, so a --path or
# --agents-file containing whitespace or glob characters is word-split and
# pathname-expanded on the way in. The install then writes nothing while still
# reporting "Done! Installed 2 tool(s)" and exiting 0 — a silent miss, which is
# why the exit-status assertion below cannot catch it on its own and the file
# count is what actually pins the regression.
#
# Two tools are required: a single tool stays on the serial path and never
# reaches the worker spawn.
#
# --jobs 1 is deliberate. Workers are still spawned through the same xargs/sh
# hand-off, so argument propagation — the thing under test — is exercised in
# full; serializing them just keeps a second, unrelated defect out of this case.
# With two workers running concurrently against one shared --path, the parent
# exits non-zero on roughly 3 runs in 5 (measured on macOS, bash 3.2) once the
# workers actually copy anything. That race is invisible on main only because
# the workers currently install nothing at all. See the PR discussion.
# ---------------------------------------------------------------------------
echo ""
echo "parallel workers"

# Two tools that write the same filenames into one shared --path would silently
# overwrite each other (claude-code and copilot both copy the raw source under
# its own name). The installer must refuse, not clobber. Both tools work under
# --no-convert, which keeps this case cheap in CI.
home="$(sandbox path-collision)"
dest="$home/My [Agents]/dest dir"
run_install "$home" --tool claude-code,copilot --no-convert --agent "$FIRST_ENG_SLUG" --path "$dest"
assert_eq 1 "$RUN_STATUS" "two tools that write the same filenames into one --path are refused"
assert_eq 1 "$(printf '%s' "$RUN_OUT" | grep -c 'overwrite')" "the refusal explains the collision"
assert_eq 0 "$(count_md "$dest")" "a refused install writes nothing"

# A source file's own name is not always <division>-<slug>.md: 73 agents are
# named <slug>.md, which is what the converted .md tools write. claude-code and
# qwen with one of those used to report two successful installs while qwen's
# file replaced Claude Code's. The refusal comes before any conversion, so this
# stays cheap too.
slug_named="$(for f in "$REPO_ROOT"/game-development/*.md; do
  is_agent_file "$f" && [[ "$(basename "$f" .md)" == "$(agent_slug "$f")" ]] && { agent_slug "$f"; break; }
done)"
home="$(sandbox path-collision-slug-named)"
dest="$home/dest"
run_install "$home" --tool claude-code,qwen --agent "$slug_named" --path "$dest"
assert_eq 1 "$RUN_STATUS" "claude-code and qwen share <slug>.md names, so one --path is refused ($slug_named)"
assert_eq 0 "$(count_md "$dest")" "the refused claude-code+qwen install writes nothing"

# The propagation cases below therefore use a NON-colliding pair: claude-code
# writes .md and codex writes <slug>.toml, so BOTH outputs must
# survive in the shared --path — which is a stronger check than one tool's count
# alone (a count of 1 cannot tell "two wrote, one clobbered" from "one wrote").
# codex has no committed output (integrations/ is generated and gitignored), so
# these cases let the installer convert.
home="$(sandbox parallel-serial-control)"
dest="$home/My [Agents]/dest dir"
list="$home/my agents list.txt"
{ echo "# same selection as the parallel case below"; echo "$FIRST_ENG_SLUG"; } > "$list"
run_install "$home" --tool claude-code,codex --agents-file "$list" --path "$dest"
assert_eq 0 "$RUN_STATUS" "serial control: two non-colliding tools, spaced/globbed --path, exits 0"
assert_eq 1 "$(count_md "$dest")" "serial control: claude-code installs exactly the one selected agent"
assert_eq 1 "$(find "$dest" -maxdepth 1 -name '*.toml' -type f 2>/dev/null | wc -l | tr -d ' ')" \
  "serial control: codex's output survives alongside claude-code's"

home="$(sandbox parallel)"
dest="$home/My [Agents]/dest dir"
list="$home/my agents list.txt"
{ echo "# one agent, listed in a file whose own path has spaces"; echo "$FIRST_ENG_SLUG"; } > "$list"
run_install "$home" --tool claude-code,codex --parallel --jobs 1 --agents-file "$list" --path "$dest"
# This used to pass for the wrong reason: the workers get the spaced path split
# into words, reject the stray words as unknown options, and usage() exited 0,
# so every worker "succeeded" having installed nothing (the count below).
# Unknown options exit 1 now, so the exit code tells the truth until #755 lands.
xfail_eq 0 "$RUN_STATUS" "--parallel with a spaced/globbed --path exits 0" "PR #755"
xfail_eq 1 "$(count_md "$dest")" \
  "--parallel installs exactly the one selected agent (spaced --path + --agents-file)" "PR #755"

# ---------------------------------------------------------------------------
# 5. Selection filters
# ---------------------------------------------------------------------------
echo ""
echo "selection"

home="$(sandbox division)"
dest="$home/dest"
run_install "$home" --tool claude-code --division engineering --path "$dest"
assert_eq "$ENG_AGENTS" "$(count_md "$dest")" "--division installs only that division"

home="$(sandbox agent)"
dest="$home/dest"
run_install "$home" --tool claude-code --agent "$FIRST_ENG_SLUG" --path "$dest"
assert_eq 1 "$(count_md "$dest")" "--agent installs exactly one agent"

home="$(sandbox agents-file)"
dest="$home/dest"
list="$home/agents.txt"
{ echo "# comment line"; echo ""; echo "$FIRST_ENG_SLUG"; } > "$list"
run_install "$home" --tool claude-code --agents-file "$list" --path "$dest"
assert_eq 1 "$(count_md "$dest")" "--agents-file skips comments and blank lines"

home="$(sandbox unknown-tool)"
run_install "$home" --tool definitely-not-a-tool
[[ "$RUN_STATUS" -ne 0 ]] && pass "unknown --tool exits non-zero" \
  || fail "unknown --tool exits non-zero" "exited 0"

# On bash 3.2 under set -e, an EXIT trap runs with $? = 0 after an expansion
# error, so with the trap in main's own shell a flag missing its value printed
# the error and exited 0. The temp file that trap removes must still be removed.
home="$(sandbox missing-value)"
mkdir -p "$home/tmp"
RUN_OUT="$(HOME="$home" TMPDIR="$home/tmp" "$INSTALL" --no-interactive --tool 2>&1)"; RUN_STATUS=$?
[[ "$RUN_STATUS" -ne 0 ]] && pass "--tool with no value exits non-zero" \
  || fail "--tool with no value exits non-zero" "exited 0"
assert_eq 0 "$(find "$home/tmp" -name 'agency-install-skipped.*' | wc -l | tr -d ' ')" \
  "an installer that exits on an error removes its temp file"

# ---------------------------------------------------------------------------
# 6. --link and idempotency
# ---------------------------------------------------------------------------
echo ""
echo "link + repeat runs"

home="$(sandbox link)"
dest="$home/dest"
run_install "$home" --tool claude-code --link --division engineering --path "$dest"
links=$(find "$dest" -maxdepth 1 -type l | wc -l | tr -d ' ')
assert_eq "$ENG_AGENTS" "$links" "--link creates symlinks, not copies"

home="$(sandbox idempotent)"
dest="$home/dest"
run_install "$home" --tool claude-code --division engineering --path "$dest"
first=$(count_md "$dest")
run_install "$home" --tool claude-code --division engineering --path "$dest"
assert_eq "$first" "$(count_md "$dest")" "re-running installs the same set, not duplicates"

# A project-owned symlink with an agent's filename must not redirect a copy
# into another file outside the selected destination.
home="$(sandbox symlink-destination)"
dest="$home/dest"
mkdir -p "$dest"
printf 'KEEP THIS FILE\n' > "$home/sentinel"
ln -s "$home/sentinel" "$dest/$(basename "$FIRST_ENG_FILE")"
SECOND_ENG_FILE="$(agent_files_in engineering | awk 'NR==2')"
SECOND_ENG_SLUG="$(agent_slug "$SECOND_ENG_FILE")"
run_install "$home" --tool claude-code --no-convert --agent "$FIRST_ENG_SLUG,$SECOND_ENG_SLUG" --path "$dest"
assert_eq 0 "$RUN_STATUS" "a foreign agent-file symlink is skipped, not fatal"
assert_eq 'KEEP THIS FILE' "$(cat "$home/sentinel")" "symlink target is not overwritten"
assert_eq true "$([[ -L "$dest/$(basename "$FIRST_ENG_FILE")" ]] && echo true || echo false)" "the foreign symlink itself is left in place"
assert_eq true "$([[ -f "$dest/$(basename "$SECOND_ENG_FILE")" && ! -L "$dest/$(basename "$SECOND_ENG_FILE")" ]] && echo true || echo false)" "the rest of the selection still installs"
assert_eq true "$(grep -q 'Not installed: 1 file' <<<"$RUN_OUT" && echo true || echo false)" "the summary reports the skipped file"

# An agent's folder that is a symlink belongs to someone else (a user's own
# skill, another tool's copy): writing SKILL.md through it changed files outside
# the destination. DSH stands in for the older skill-folder tools
# (Antigravity, Osaurus, DSH and Kimi share skip_linked_dir); OpenClaw counts
# and registers its workspaces, so it gets its own case.
for tool in dsh mcode; do
  home="$(sandbox "symlink-skill-folder-$tool")"
  dest="$home/skills"
  mkdir -p "$dest" "$home/elsewhere"
  printf 'KEEP THIS FILE\n' > "$home/elsewhere/SKILL.md"
  ln -s "$home/elsewhere" "$dest/agency-$FIRST_ENG_SLUG"
  run_install "$home" --tool "$tool" --agent "$FIRST_ENG_SLUG,$SECOND_ENG_SLUG" --path "$dest"
  assert_eq 0 "$RUN_STATUS" "$tool: a symlinked skill folder is skipped, not fatal"
  assert_eq 'KEEP THIS FILE' "$(cat "$home/elsewhere/SKILL.md")" "$tool: nothing is written through a symlinked skill folder"
  assert_eq true "$([[ -f "$dest/agency-$SECOND_ENG_SLUG/SKILL.md" ]] && echo true || echo false)" "$tool: the other skill still installs"
  assert_eq true "$(grep -q 'Not installed: 1 file' <<<"$RUN_OUT" && echo true || echo false)" "$tool: the summary reports the skipped skill folder"
done
# An empty linked folder has no file for the copy step to protect.
home="$(sandbox symlink-empty-skill-folder)"
dest="$home/skills"
mkdir -p "$dest" "$home/elsewhere"
ln -s "$home/elsewhere" "$dest/agency-$FIRST_ENG_SLUG"
run_install "$home" --tool mcode --agent "$FIRST_ENG_SLUG" --path "$dest"
assert_eq 0 "$(find "$home/elsewhere" -type f | wc -l | tr -d ' ')" "mcode: nothing is written into an empty linked folder"

# MiniMax Code ignores linked skill files, so --link copies for it. A tool that
# does load them still gets links in the same run.
home="$(sandbox mcode-link)"
run_install "$home" --tool mcode,dsh --agent "$FIRST_ENG_SLUG" --link
f="$home/.minimax/skills/agency-$FIRST_ENG_SLUG/SKILL.md"
assert_eq true "$([[ "$RUN_STATUS" == 0 && -f "$f" && ! -L "$f" ]] && echo true || echo false)" "mcode --link installs a regular file"
assert_eq true "$([[ -L "$home/.dsh/skills/agency-$FIRST_ENG_SLUG/SKILL.md" ]] && echo true || echo false)" "--link still links for the other tool"

# PATH without a real openclaw binary: the case is about files, not registration.
home="$(sandbox symlink-workspace)"
dest="$home/workspaces"
mkdir -p "$dest" "$home/elsewhere"
ln -s "$home/elsewhere" "$dest/$FIRST_ENG_SLUG"
RUN_OUT="$(HOME="$home" PATH="/usr/bin:/bin:/usr/sbin:/sbin" "$INSTALL" --no-interactive \
  --tool openclaw --agent "$FIRST_ENG_SLUG" --path "$dest" 2>&1)"; RUN_STATUS=$?
assert_eq 0 "$RUN_STATUS" "a symlinked OpenClaw workspace is skipped, not fatal"
assert_eq 0 "$(find "$home/elsewhere" -type f | wc -l | tr -d ' ')" "nothing is written through a symlinked workspace"
assert_eq 0 "$(grep -c 'no generated workspaces' <<<"$RUN_OUT")" "a skipped workspace is not reported as missing output"

# A file where an agent's folder belongs is an error, not a skip: the tool
# fails and says so, and the tools after it still install.
home="$(sandbox file-in-folder-place)"
dest="$home/skills"
mkdir -p "$dest"
printf 'NOT A FOLDER\n' > "$dest/agency-$FIRST_ENG_SLUG"
run_install "$home" --tool dsh,claude-code --agent "$FIRST_ENG_SLUG" --path "$dest"
[[ "$RUN_STATUS" -ne 0 ]] && pass "a file in place of a skill folder fails the install" \
  || fail "a file in place of a skill folder fails the install" "exited 0"
assert_eq 'NOT A FOLDER' "$(cat "$dest/agency-$FIRST_ENG_SLUG")" "the file in the way is left alone"
assert_eq 1 "$(count_md "$dest")" "a tool after the failed one still installs"

# A leaf SKILL.md that is a symlink to a directory must not take the copy
# into that directory.
home="$(sandbox symlink-leaf-to-dir)"
dest="$home/skills"
mkdir -p "$dest/agency-$FIRST_ENG_SLUG" "$home/elsewhere"
ln -s "$home/elsewhere" "$dest/agency-$FIRST_ENG_SLUG/SKILL.md"
run_install "$home" --tool dsh --agent "$FIRST_ENG_SLUG" --path "$dest"
assert_eq 0 "$RUN_STATUS" "a SKILL.md linked to a directory is skipped, not fatal"
assert_eq 0 "$(find "$home/elsewhere" -type f | wc -l | tr -d ' ')" "nothing is copied into a directory a SKILL.md links to"
assert_eq true "$(grep -q 'Not installed: 1 file' <<<"$RUN_OUT" && echo true || echo false)" "the summary reports the skipped SKILL.md"

# Switching from --link to a copy replaces our own links, and never writes
# through them into the clone's source files.
home="$(sandbox link-then-copy)"
dest="$home/dest"
src_sum="$(cksum < "$FIRST_ENG_FILE")"
run_install "$home" --tool claude-code --no-convert --agent "$FIRST_ENG_SLUG" --path "$dest" --link
assert_eq true "$([[ -L "$dest/$(basename "$FIRST_ENG_FILE")" ]] && echo true || echo false)" "--link installs a symlink"
run_install "$home" --tool claude-code --no-convert --agent "$FIRST_ENG_SLUG" --path "$dest"
assert_eq 0 "$RUN_STATUS" "a copy install over our own --link install succeeds"
assert_eq true "$([[ -f "$dest/$(basename "$FIRST_ENG_FILE")" && ! -L "$dest/$(basename "$FIRST_ENG_FILE")" ]] && echo true || echo false)" "our own link is replaced by a real copy"
assert_eq "$src_sum" "$(cksum < "$FIRST_ENG_FILE")" "the clone's source file is unchanged"

# ---------------------------------------------------------------------------
echo ""
if [[ $xfailed -gt 0 ]]; then
  echo "Results: $passed passed, $failed failed, $xfailed known-broken (xfail)."
else
  echo "Results: $passed passed, $failed failed."
fi
if [[ $failed -gt 0 ]]; then
  echo "FAILED"
  exit 1
fi
echo "PASSED"
