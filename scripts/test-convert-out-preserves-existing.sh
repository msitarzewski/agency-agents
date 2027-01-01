#!/usr/bin/env bash
# Custom --out must never prune files the converter did not generate.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

mkdir -p "$scratch/repo/scripts" "$scratch/repo/engineering" \
  "$scratch/repo/integrations/opencode" "$scratch/cfg/opencode/sub"
cp "$SCRIPT_DIR/convert.sh" "$SCRIPT_DIR/lib.sh" "$scratch/repo/scripts/"
cat > "$scratch/repo/engineering/example.md" <<'EOF'
---
name: Example Agent
description: Example
color: blue
---
# Example Agent
EOF

# A real config dir: neither the file nor the subdirectory belongs to convert.sh.
printf '{"keep":1}\n' > "$scratch/cfg/opencode/opencode.json"
printf 'notes\n' > "$scratch/cfg/opencode/sub/notes.txt"

bash "$scratch/repo/scripts/convert.sh" --tool opencode --out "$scratch/cfg" > "$scratch/custom.log" 2>&1

[[ "$(cat "$scratch/cfg/opencode/opencode.json")" == '{"keep":1}' ]] || {
  echo 'FAIL: custom --out deleted an existing config file' >&2; exit 1; }
[[ "$(cat "$scratch/cfg/opencode/sub/notes.txt")" == 'notes' ]] || {
  echo 'FAIL: custom --out deleted an existing config directory' >&2; exit 1; }
[[ -f "$scratch/cfg/opencode/agents/example-agent.md" ]] || {
  echo 'FAIL: custom --out did not generate output' >&2; exit 1; }
grep -q 'custom --out: existing files are preserved' "$scratch/custom.log" || {
  echo 'FAIL: custom --out did not warn that cleanup was skipped' >&2; exit 1; }

# The repo-owned integrations/ tree must still prune stale generated files.
printf 'stale\n' > "$scratch/repo/integrations/opencode/stale.md"
bash "$scratch/repo/scripts/convert.sh" --tool opencode > "$scratch/default.log" 2>&1
[[ ! -e "$scratch/repo/integrations/opencode/stale.md" ]] || {
  echo 'FAIL: default integrations output was not pruned' >&2; exit 1; }
[[ -f "$scratch/repo/integrations/opencode/agents/example-agent.md" ]] || {
  echo 'FAIL: default integrations output was not generated' >&2; exit 1; }

echo 'PASS: custom --out preserves unrelated files; default output still prunes stale files'
