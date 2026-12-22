#!/bin/sh
# Tests for scripts/. Usage: sh tests/test.sh
S=$(cd "$(dirname "$0")/../scripts" && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; fail=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; }
has() { printf '%s' "$out" | grep -qF -- "$1"; }

new none; out=$(sh "$S/digest.sh"); ok "digest without setup explains and exits 0" '[ $? = 0 ] && has "NOT SET UP"'
new nocommit; ok "setup needs a commit choice, writes nothing" '! sh "$S/setup.sh" 2>/dev/null && [ -z "$(ls -A)" ]'
new outside; ok "setup rejects paths outside the project" '! sh "$S/setup.sh" --commit no --log ../x.md 2>/dev/null && [ -z "$(ls -A)" ]'

new "with space"; sh "$S/setup.sh" --commit yes >/dev/null
ok "new project gets all files" '[ -f .relay ] && [ -f docs/STATUS.md ] && [ -f docs/LOG.md ] && [ -d docs/plans ] && [ -f CLAUDE.md ]'
a=$(cat .relay CLAUDE.md docs/*.md | cksum); sh "$S/setup.sh" --commit no >/dev/null
ok "second setup changes nothing" '[ "$a" = "$(cat .relay CLAUDE.md docs/*.md | cksum)" ]'
mkdir -p a/b; cd a/b; out=$(sh "$S/digest.sh"); ok "digest works from a subfolder" 'has "commit=yes" && has "none (the user"'

new old; mkdir notes; echo mine > notes/now.md; printf 'my rules' > CLAUDE.md
sh "$S/setup.sh" --commit no --status notes/now.md >/dev/null
ok "existing files are kept" '[ "$(cat notes/now.md)" = mine ] && [ "$(head -1 CLAUDE.md)" = "my rules" ] && grep -q "notes/now.md" CLAUDE.md'

cat > docs/plans/01-old.md <<'P'
Status: DONE
- [ ] 9. [opus] stale
P
cat > docs/plans/02-draft.md <<'P'
Status: DRAFT
- [ ] 1. [opus] drafted
P
cat > docs/plans/03-live.md <<'P'
Status: APPROVED
## Decisions
- use argparse
## Batches
1. [opus] tasks 1, 2: design
2. [sonnet] tasks 3-5: code
3. [haiku] task 6: tidy
## Tasks
- [x] 1. [opus] a
- [x] 2. [opus] b
- [x] 3. [sonnet] c
- [ ] 4. [sonnet] d
- [ ] 6. [haiku] f
P
out=$(sh "$S/digest.sh")
ok "approved plan wins over draft and done" 'has 03-live && ! has stale && ! has drafted'
ok "next batch found through a range" 'has "NEXT BATCH: 2. [sonnet]"'
ok "decisions are shown" 'has "use argparse"'
ok "ticked tasks are left out" '! has "[opus] a" && has "[sonnet] d"'
sed 's/- \[ \]/- [x]/; s/$/\r/' docs/plans/03-live.md > t && mv t docs/plans/03-live.md
out=$(sh "$S/digest.sh"); ok "finished plan with CRLF" 'has "every task is ticked"'
printf 'status=../../secret\nlog=$(touch pwned)\ncommit=yes\n' > .relay
out=$(sh "$S/digest.sh"); ok "hostile settings are not used or run" 'has "status=docs/STATUS.md" && [ ! -e pwned ]'
out=$(sh "$S/digest.sh" --rules); ok "--rules adds the rules" 'has "relay rules"'
out=$(sh "$S/digest.sh" --rules --handoff); ok "options combine" 'has "relay rules" && has "handoff steps"'
exit $fail
