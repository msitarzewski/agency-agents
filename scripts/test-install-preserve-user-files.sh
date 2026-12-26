#!/usr/bin/env bash
#
# test-install-preserve-user-files.sh — a copy install never loses a file the
# user wrote or edited, and still updates the files it installed itself.
#
# Runs against a small copy of the repo with HOME in a scratch directory. The
# DSH layout (<skill>/SKILL.md) stands in for tools that predate install
# records; "newtool" is a tool added after them.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
scratch="$(mktemp -d)" && scratch="$(cd "${scratch:?}" && pwd -P)" && [[ -n "$scratch" ]] || {
  echo 'FAIL: could not create a scratch directory' >&2; exit 1; }
trap 'chmod -R u+w "${scratch:?}" 2>/dev/null; rm -rf "${scratch:?}"' EXIT
repo="${scratch:?}/repo"
failed=0

ok()  { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; failed=$((failed + 1)); }
check() { local label="$1"; shift; if "$@"; then ok "$label"; else bad "$label"; fi; }
has()  { [[ -f "$1" ]] && [[ "$(cat "$1")" == "$2" ]]; }
says() { grep -qF -- "$1" "$scratch/out"; }

mkdir -p "$repo/scripts" "$repo/engineering"
cp "$SCRIPT_DIR/install.sh" "$SCRIPT_DIR/lib.sh" "$repo/scripts/"
cp "$SCRIPT_DIR/../divisions.json" "$repo/"
# newtool: same installer as dsh, own destination.
sed -e 's/^ALL_TOOLS=(/ALL_TOOLS=(newtool /' \
    -e 's/^    dsh)  *install_dsh .*/&\
    newtool)     DSH_SKILLS_DIR="$HOME\/.newtool\/skills" install_dsh ;;/' \
  "$SCRIPT_DIR/install.sh" > "$repo/scripts/install.sh"

# release <text> — what the repo ships now.
release() {
  local n
  for n in one two; do
    mkdir -p "$repo/integrations/dsh/agency-$n"
    printf '%s %s\n' "$n" "$1" > "$repo/integrations/dsh/agency-$n/SKILL.md"
  done
}
# fresh — an empty HOME inside the scratch directory.
fresh() {
  rm -rf "${scratch:?}/home"
  mkdir -p "${scratch:?}/home"
  export HOME="${scratch:?}/home"
  state="$HOME/.local/state/agency-agents"; skills="$HOME/.dsh/skills"
}
install() { bash "$repo/scripts/install.sh" --no-convert --no-interactive "$@" > "$scratch/out" 2>&1; status=$?; }
backups() { find "$state/backups" -type f 2>/dev/null | wc -l | tr -d ' '; }
clean() { [[ -z "$(find "$HOME" -name '*.agency-new.*' -o -name '*.agency-old.*' -o -name '*.pending*')" ]]; }
# shim <command> <script> — for one install, run <script> before the real
# command. It sees the command's arguments; "exit 1" makes the command fail.
shim() {
  rm -rf "${scratch:?}/bin"; mkdir -p "${scratch:?}/bin"
  { printf '#!/bin/bash\nfor last; do :; done\n%s\n' "$2"; printf 'exec %s "$@"\n' "$(command -v "$1")"; } > "$scratch/bin/$1"
  chmod +x "$scratch/bin/$1"
}
shimmed() { local old_path="$PATH"; PATH="$scratch/bin:$PATH"; install "$@"; PATH="$old_path"; }
plant() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; }

echo "files the installer recorded"
fresh; release v1; install --tool dsh
check "first install succeeds"               test "$status" -eq 0
check "first install writes the file"        has "$skills/agency-one/SKILL.md" 'one v1'
release v2; install --tool dsh
check "an unedited copy is updated"          has "$skills/agency-one/SKILL.md" 'one v2'
check "an unedited copy needs no backup"     test "$(backups)" -eq 0
check "no temporary files are left"          clean
check "records are private"                  test -z "$(find "$state/records" -type f ! -perm 600)"
plant "$skills/agency-one/SKILL.md" 'my edit'
release v3; install --tool dsh
check "an edited copy is kept"               has "$skills/agency-one/SKILL.md" 'my edit'
check "the kept file is reported"            says "Kept $skills/agency-one/SKILL.md"
check "with the reason"                      says 'it changed after this script installed it'
check "the summary lists the kept file"      says 'Not installed: 1 file(s), for the reasons shown:'
check "without telling anyone to delete it"  says 'move what is there now somewhere safe'
check "the other files still update"         has "$skills/agency-two/SKILL.md" 'two v3'
check "keeping a file is not a failure"      test "$status" -eq 0
install --tool dsh
check "it is kept on every later run"        has "$skills/agency-one/SKILL.md" 'my edit'
rm "$skills/agency-one/SKILL.md"; install --tool dsh
check "moving it away brings ours back"      has "$skills/agency-one/SKILL.md" 'one v3'
release v4; install --tool dsh
check "and it updates again after that"      has "$skills/agency-one/SKILL.md" 'one v4'

echo "no record, tool older than records"
fresh; release v1
plant "$skills/agency-one/SKILL.md" 'custom'
plant "$skills/agency-two/SKILL.md" 'two v1'
chmod 640 "$skills/agency-one/SKILL.md"
install --tool dsh
copy="$(find "$state/backups" -type f 2>/dev/null)"
check "the file is updated"                  has "$skills/agency-one/SKILL.md" 'one v1'
check "its permissions are unchanged"        test -n "$(find "$skills/agency-one/SKILL.md" -perm 640)"
check "only the differing file is backed up" test "$(backups)" -eq 1
check "the backup holds the old content"     has "${copy:-/none}" 'custom'
check "the backup folder is private"         test -n "$(find "$state/backups" -prune -perm 700 2>/dev/null)"
check "one line reports the backups"         test "$(grep -c 'have no install record' "$scratch/out")" -eq 1
# Follow the restore command exactly as printed.
restore="$(sed -n 's/.*for example: \(cp .*\)$/\1/p' "$scratch/out")"
check "a restore command is printed"         test -n "$restore"
eval "$restore"
check "the printed command restores it"      has "$skills/agency-one/SKILL.md" 'custom'
release v2; install --tool dsh
check "a restored file stays"                has "$skills/agency-one/SKILL.md" 'custom'
check "a file equal to ours was recorded"    has "$skills/agency-two/SKILL.md" 'two v2'
check "no second backup is made"             test "$(backups)" -eq 1
rm -rf "${state:?}/records/dsh"; install --tool dsh
check "deleting the records updates all"     has "$skills/agency-one/SKILL.md" 'one v2'
check "after backing the file up"            test "$(backups)" -eq 2

echo "a backup that cannot be made"
fresh; release v1; plant "$skills/agency-one/SKILL.md" 'custom'
mkdir -p "$state"; printf 'in the way\n' > "$state/backups"
install --tool dsh
check "the file is left alone"               has "$skills/agency-one/SKILL.md" 'custom'
check "the tool fails"                       test "$status" -ne 0
check "the error names the cause"            says 'could not create a backup folder'
# A cp that damages backups must be caught by the check, not trusted.
fresh; plant "$skills/agency-one/SKILL.md" 'custom'
shim cp "case \"\$last\" in */backups/*) printf damaged > \"\$last\"; exit 0 ;; esac"
shimmed --tool dsh
check "a damaged backup stops the update"    has "$skills/agency-one/SKILL.md" 'custom'
check "and fails the tool"                   test "$status" -ne 0

echo "a record that cannot be written or trusted"
fresh; release v1
for n in one two; do plant "$skills/agency-$n/SKILL.md" 'custom'; done
mkdir -p "$state"; printf 'in the way\n' > "$state/records"
install --tool dsh
check "both files are left alone"            test "$(cat "$skills"/agency-*/SKILL.md | grep -c custom)" -eq 2
check "the tool fails"                       test "$status" -ne 0
for n in record pending; do
  fresh; release v1; install --tool dsh
  rec="$state/records/dsh$skills/agency-one/SKILL.md"; [[ $n == pending ]] && rec="$rec.pending"
  plant "$skills/agency-one/SKILL.md" 'custom'
  rm -f "$rec"; ln -s "$skills/agency-one/SKILL.md" "$rec"
  release v2; install --tool dsh
  check "a linked $n does not pass for ours" has "$skills/agency-one/SKILL.md" 'custom'
  check "and fails the tool"                 test "$status" -ne 0
done

fresh; release v1; plant "$skills/SKILL.md.pending" 'personal'
mkdir -p "$state/records/dsh$skills"; ln -s "$skills" "$state/records/dsh$skills/agency-one"
install --tool dsh
check "a linked record folder is refused"    has "$skills/SKILL.md.pending" 'personal'
check "and fails the tool"                   test "$status" -ne 0
fresh; release v1; plant "$skills/agency-one/SKILL.md" 'one v2'
printf 'one v2\nrest\n' > "$repo/integrations/dsh/agency-one/SKILL.md"
shim cat 'case "$1" in */dsh/agency-one/*) head -n 1 "$1"; exit 1 ;; esac'
shimmed --tool dsh
check "a half-written record fails the tool" test "$status" -ne 0
check "and leaves nothing behind"            clean
release v3; install --tool dsh
check "and never passes for a real one"      test "$(backups)" -eq 1

# exec keeps the process number, so this is the exact name the run will use.
fresh; release v1
bash -c 'f="$1.pending.$$"; mkdir -p "${f%/*}"; echo personal > "$f"; echo "$f" > "$2"
  exec bash "$3" --no-convert --no-interactive --tool dsh' _ \
  "$state/records/dsh$skills/agency-one/SKILL.md" "$scratch/taken" "$repo/scripts/install.sh" > "$scratch/out" 2>&1
status=$?
check "a file at our temporary name is safe" has "$(cat "$scratch/taken")" 'personal'
check "and fails the tool"                   test "$status" -ne 0
check "and is named in the error"            says "$(cat "$scratch/taken") is in the way"
fresh; release v1; install --tool dsh; release v2
bash -c 'f="$1/.SKILL.md.agency-new.$$"; echo personal > "$f"; echo "$f" > "$2"
  exec bash "$3" --no-convert --no-interactive --tool dsh' _ \
  "$skills/agency-one" "$scratch/taken" "$repo/scripts/install.sh" > "$scratch/out" 2>&1
status=$?
check "so is one beside the agent"           has "$(cat "$scratch/taken")" 'personal'
check "which fails the tool"                 test "$status" -ne 0
check "is named in the error"                says "$(cat "$scratch/taken") is in the way"
check "and leaves the agent alone"           has "$skills/agency-one/SKILL.md" 'one v1'
fresh; mkdir -p "$HOME/.local"; printf 'in the way\n' > "$HOME/.local/state"
install --tool dsh
check "no state folder fails the tool"       test "$status" -ne 0
check "saying why"                           says 'could not write an install record'

echo "a run that stops part-way"
fresh; release v1; install --tool dsh; release v2
shim mv 'case "$last" in */records/*.pending) exit 1 ;; esac'
shimmed --tool dsh
check "a record that cannot be announced"    has "$skills/agency-one/SKILL.md" 'one v1'
check "fails the tool"                       test "$status" -ne 0
check "without leaving a part of it"         clean
shim mv 'case "$last" in */records/*SKILL.md) exit 1 ;; esac'
shimmed --tool dsh
check "an unfinished record fails the tool"  test "$status" -ne 0
release v3; install --tool dsh
check "the next run knows its own file"      test "$(cat "$skills"/agency-*/SKILL.md | grep -c v3)" -eq 2
check "and leaves nothing behind"            clean
fresh; release v1; install --tool dsh; release v2
plant "$state/records/dsh$skills/agency-one/SKILL.md.pending" 'one v2'
install --tool dsh
check "a stop before the swap is retried"    has "$skills/agency-one/SKILL.md" 'one v2'
fresh; release v1; install --tool dsh --link
shim mv 'case "$*" in *agency-new*) exit 1 ;; esac'
shimmed --tool dsh
check "a failed swap puts a link back"       test "$(find "$skills" -name SKILL.md -type l | wc -l)" -eq 2
check "and fails the tool"                   test "$status" -ne 0

echo "links kept as Windows shortcuts"
# Git Bash with winsymlinks:lnk: once moved, a link is a plain shortcut file.
shortcut='from="${@: -2:1}"
if [[ "$last" == *agency-old* && -L "$from" ]]; then
  printf "L\\0\\0\\0\\001\\024\\002\\0\\0\\0\\0\\0\\300\\0\\0\\0\\0\\0\\0\\106 shortcut" > "$last"; rm -f "$from"; exit 0
fi'
fresh; release v1; install --tool dsh --link; release v2
shim mv "$shortcut"
shimmed --tool dsh
check "ours becomes a copy"                  has "$skills/agency-one/SKILL.md" 'one v2'
check "and the tool succeeds"                test "$status" -eq 0
check "nothing is left behind"               clean
fresh; release v1; install --tool dsh --link
shim mv "$shortcut
case \"\$*\" in *agency-new*) exit 1 ;; esac"
shimmed --tool dsh
check "a failed swap makes the link again"   test "$(find "$skills" -name SKILL.md -type l | wc -l)" -eq 2
check "and fails the tool"                   test "$status" -ne 0
check "without leaving a part of it"         clean
# Keep the failing mv above. Git Bash can copy instead of creating a link.
for mode in failure copy; do
  fresh; install --tool dsh --link
  [[ -L "$skills/agency-one/SKILL.md" ]] || { echo '  SKIP shortcut rollback requires symlinks'; break; }
  action='exit 1'
  [[ "$mode" == copy ]] && action='exec cp "$2" "$3"'
  printf '#!/bin/bash\n%s\n' "$action" > "$scratch/bin/ln"
  chmod +x "$scratch/bin/ln"
  shimmed --tool dsh
  aside="$(find "$skills" -name '*.agency-old.*')"
  check "ln $mode stops the install"          test "$status" -ne 0
  check "ln $mode preserves the shortcut"     test -s "$aside"
  check "ln $mode gives safe retry advice"    says "Leave $aside in place. Check the destination and retry the copy install."
done
fresh; release v1; install --tool dsh --link; release v2
shim mv 'case "$last" in *agency-one/*agency-old*) rm -f "${@: -2:1}"; printf "late save\n" > "${@: -2:1}" ;; esac'
shimmed --tool dsh
check "a file saved over the link is kept"   has "$skills/agency-one/SKILL.md" 'late save'

echo "a save while the installer runs"
late='printf "late save\n" > "$HOME/.dsh/skills/agency-one/SKILL.md"'
fresh; release v1; mkdir -p "$skills"
shim mv "case \"\$*\" in *agency-new*agency-one/SKILL.md) $late ;; esac"
shimmed --tool dsh
check "kept when the file is new"            has "$skills/agency-one/SKILL.md" 'late save'
fresh; release v1; install --tool dsh; release v2; shimmed --tool dsh
check "kept after the old file moved"        has "$skills/agency-one/SKILL.md" 'late save'
fresh; release v1; install --tool dsh; release v2
shim mv "case \"\$last\" in *agency-one/*agency-old*) $late ;; esac"
shimmed --tool dsh
check "kept before the old file moved"       has "$skills/agency-one/SKILL.md" 'late save'
check "and reported"                         says 'changed while this script was running'
check "the other file still updates"         has "$skills/agency-two/SKILL.md" 'two v2'
check "nothing is left behind"               clean
fresh; release v1; install --tool dsh; release v2; plant "$scratch/same" 'one v2'
shim mv "case \"\$*\" in *agency-new*agency-one/SKILL.md) ln -s '$scratch/same' \"\$last\" ;; esac"
shimmed --tool dsh
check "a link that appears is not ours"      test -L "$skills/agency-one/SKILL.md"
check "even with the same text"              says "Kept $skills/agency-one/SKILL.md"

fresh; release v1; install --tool dsh; release v2
shim mv "case \"\$*\" in *agency-old*agency-one/SKILL.md) exit 1 ;; *agency-one/*agency-old*) $late ;; esac"
shimmed --tool dsh
aside="$(find "$skills" -name '*.agency-old.*')"
check "a failed put-back fails the tool"     test "$status" -ne 0
check "and names the file that holds it"     says "Your file is safe in ${aside:-nothing}"
check "which has the late save"              has "${aside:-/none}" 'late save'
install --tool dsh
check "a later run still points to it"       says "found ${aside:-nothing}"
check "and does not delete it"               has "${aside:-/none}" 'late save'

echo "two installs at once"
# The second install runs in full right after the first moved the old file.
fresh; release v1; install --tool dsh; release v2
plant "$skills/agency-two/.SKILL.md.agency-old.notes" 'my notes'
plant "$skills/agency-two/.SKILL.md.agency-old.notes.agency-old.123" 'my notes'
shim mv "case \"\$last\" in *agency-one/*agency-old*) '$(command -v mv)' \"\$@\" || exit 1
  PATH='$PATH' bash '$repo/scripts/install.sh' --no-convert --no-interactive --tool dsh > '$scratch/second' 2>&1; exit 0 ;; esac"
shimmed --tool dsh
check "the new version is in place"          test "$(cat "$skills"/agency-*/SKILL.md | grep -c v2)" -eq 2
check "the second says one may be running"   grep -q 'still running. Wait until all installs finish' "$scratch/second"
check "the first says where the old file is" says 'The file that was there before is in'
check "and it is there"                      has "$(find "$skills/agency-one" -name '*.agency-old.*')" 'one v1'
check "the first succeeds"                   test "$status" -eq 0
check "and does not list our own file"       test "$(grep -c 'Not installed\|Kept ' "$scratch/out")" -eq 0
check "an unrelated name is not reported"    test "$(cat "$scratch/out" "$scratch/second" | grep -c 'agency-old.notes')" -eq 0
check "or touched"                           has "$skills/agency-two/.SKILL.md.agency-old.notes" 'my notes'
left="$(find "$skills/agency-one" -name '*.agency-old.*')"
release v3; install --tool dsh
check "the next upgrade still works"         has "$skills/agency-one/SKILL.md" 'one v3'
check "and calls the old copy earlier"       says "found $left, set aside by an earlier install"
fresh; release v1; install --tool dsh; release v2
shim cmp 'case "$last" in */records/*agency-one/SKILL.md) printf "one v2\n" > "$HOME/.dsh/skills/agency-one/SKILL.md" ;; esac'
shimmed --tool dsh
check "an update between two checks is ours" test "$(grep -c 'Not installed\|Kept ' "$scratch/out")" -eq 0
check "and stays in place"                   has "$skills/agency-one/SKILL.md" 'one v2'

echo "files that cannot be replaced"
fresh; release v1; mkdir -p "$skills/agency-one/SKILL.md"
install --tool dsh
check "a folder in the way fails the tool"   test "$status" -ne 0
check "and nothing is written into it"       test -z "$(ls -A "$skills/agency-one/SKILL.md")"
if [[ "$(id -u)" != 0 ]]; then
  fresh; install --tool dsh; chmod 444 "$skills/agency-one/SKILL.md"; release v2; install --tool dsh
  check "a read-only file is left alone"     has "$skills/agency-one/SKILL.md" 'one v1'
  check "and fails the tool"                 test "$status" -ne 0
  check "saying why"                         says 'is read-only'
fi

echo "no cmp on the system"
fresh; release v1; mkdir -p "$scratch/nocmp"
for c in awk basename bash cat chmod cksum cp cut date dirname echo env find grep head ln ls mkdir mktemp mv nproc od \
         printf readlink rm sed seq sort sysctl tail tput tr uname wc xargs; do
  p="$(type -P "$c")" && ln -sf "$p" "$scratch/nocmp/$c"
done
old_path="$PATH"; PATH="$scratch/nocmp"; install --tool dsh; PATH="$old_path"
plant "$skills/agency-one/SKILL.md" 'custom'; release v2
PATH="$scratch/nocmp"; install --tool dsh; PATH="$old_path"
check "an edited file is still kept"         has "$skills/agency-one/SKILL.md" 'custom'
check "an unedited file still updates"       has "$skills/agency-two/SKILL.md" 'two v2'

echo "no record, tool newer than records"
fresh; release v1; plant "$HOME/.newtool/skills/agency-one/SKILL.md" 'custom'
install --tool newtool
check "the user's file is kept"              has "$HOME/.newtool/skills/agency-one/SKILL.md" 'custom'
check "the kept file is reported"            says 'it was not installed by this script'
check "files not in the way install"         has "$HOME/.newtool/skills/agency-two/SKILL.md" 'two v1'
check "nothing is backed up"                 test "$(backups)" -eq 0

echo "records belong to one tool and one destination"
fresh; release v1; install --tool dsh --path "$HOME/.newtool/skills"
install --tool dsh --path "$HOME/shared"
plant "$HOME/.newtool/skills/agency-one/SKILL.md" 'one v1'
release v2; install --tool newtool
check "another tool's record proves nothing" has "$HOME/.newtool/skills/agency-one/SKILL.md" 'one v1'
cd "$HOME" && install --tool dsh --path shared; cd "$scratch" || exit 1
check "a relative path finds its record"     has "$HOME/shared/agency-one/SKILL.md" 'one v2'
check "so it needs no backup"                test "$(backups)" -eq 0

echo "modes"
fresh; release v1; plant "$skills/agency-one/SKILL.md" 'custom'
install --tool dsh --dry-run
check "--dry-run writes no state"            test ! -e "$HOME/.local"
check "--dry-run leaves the file"            has "$skills/agency-one/SKILL.md" 'custom'
install --tool dsh,newtool --parallel
check "--parallel backs up too"              test "$(backups)" -eq 1
check "--parallel prints where"              says 'have no install record'
fresh; install --tool dsh --link
check "--link still links"                   test -L "$skills/agency-one/SKILL.md"
install --tool dsh
check "a link of ours becomes a copy"        test -f "$skills/agency-one/SKILL.md" -a ! -L "$skills/agency-one/SKILL.md"
check "with our text"                        has "$skills/agency-one/SKILL.md" 'one v1'
check "without writing through the link"     has "$repo/integrations/dsh/agency-one/SKILL.md" 'one v1'
printf 'elsewhere\n' > "$scratch/elsewhere"
rm -f "$skills/agency-one/SKILL.md"; ln -s "$scratch/elsewhere" "$skills/agency-one/SKILL.md"
release v2; install --tool dsh
check "a user's symlink is still skipped"    has "$scratch/elsewhere" 'elsewhere'
check "and still a symlink"                  test -L "$skills/agency-one/SKILL.md"

if (( failed )); then
  echo "FAIL: $failed check(s)"; exit 1
fi
echo 'PASS: user files survive a copy install, and our own copies still update'
