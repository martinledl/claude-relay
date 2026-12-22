#!/bin/sh
# Add relay to the project in the current folder. Creates what is missing, never overwrites.
# Usage: setup.sh --commit yes|no [--status FILE] [--log FILE] [--plans DIR]
set -eu
status=docs/STATUS.md log=docs/LOG.md plans=docs/plans commit=
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || { echo "missing value for $1" >&2; exit 2; }
  case $1 in
    --status) status=$2;; --log) log=$2;; --plans) plans=$2;; --commit) commit=$2;;
    *) echo "unknown option: $1" >&2; exit 2;;
  esac
  shift 2
done

if [ -f .relay ]; then
  echo "kept     .relay (existing settings win over the options)"
  get() { sed -n "s/^$1=//p" .relay | tr -d '\r' | head -1; }
  v=$(get status); status=${v:-$status}; v=$(get log); log=${v:-$log}; v=$(get plans); plans=${v:-$plans}
fi
for p in "$status" "$log" "$plans"; do
  case "/$p/" in //*|*/../*) echo "path must stay inside the project: $p" >&2; exit 2;; esac
done
if [ ! -f .relay ]; then
  case $commit in yes|no) ;; *) echo "--commit yes or --commit no is required" >&2; exit 2;; esac
  printf '%s\n' '# relay settings (paths relative to this folder)' "status=$status" "log=$log" "plans=$plans" "commit=$commit" > .relay
  echo "created  .relay"
fi

put() { # put FILE: write stdin to FILE unless it exists
  if [ -e "$1" ]; then cat >/dev/null; echo "kept     $1"
  else mkdir -p "$(dirname "$1")"; cat > "$1"; echo "created  $1"; fi
}
put "$status" <<'T'
# STATUS (keep under 40 lines; history goes to the log)

Updated: never

## State
- Relay was just set up. No plan yet.

## Next actions
1. Write the first plan: `/relay:plan <goal>`

## Needs you (only the user can do these; say what each one blocks)
- (none)

## Needs Opus (design choices too wide for a Sonnet or Haiku session)
- (none)

## Resume with
`/relay:plan <goal>`
T
put "$log" <<'T'
# LOG (newest first; read only to find out why something happened)
T
if [ -d "$plans" ]; then echo "kept     $plans/"; else mkdir -p "$plans"; echo "created  $plans/"; fi

if grep -qs 'relay:start' CLAUDE.md; then echo "kept     CLAUDE.md (relay block already there)"
else
  if [ -e CLAUDE.md ]; then echo "extended CLAUDE.md"; [ -z "$(tail -c1 CLAUDE.md)" ] || echo >> CLAUDE.md; echo >> CLAUDE.md; else echo "created  CLAUDE.md"; fi
  cat >> CLAUDE.md <<T
<!-- relay:start -->
## Relay workflow
- State: \`$status\` (now), \`$log\` (history, rarely needed), \`$plans/\` (plans). Settings: \`.relay\`.
- Start a session with \`/relay:pickup\`, end it with \`/relay:handoff\`. New work: \`/relay:plan <goal>\`.
- Tasks are tagged \`[opus]\`, \`[sonnet]\` or \`[haiku]\`: the cheapest model that can do them safely.
- Always stop and ask before (add project gates here): pushing, publishing, spending money.
<!-- relay:end -->
T
fi
