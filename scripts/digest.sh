#!/bin/sh
# Print a short project digest for a new session. Read-only; always exits 0.
# Usage: digest.sh [--rules] [--handoff]
# The options append the shared instructions from references/.
here=$(cd "$(dirname "$0")" && pwd)
extras() {
  for a in "$@"; do
    case $a in --rules|--handoff) echo; cat "$here/../references/${a#--}.md";; esac
  done
}

dir=$PWD
while [ ! -f "$dir/.relay" ] && [ "$dir" != / ]; do dir=$(dirname "$dir"); done
if [ ! -f "$dir/.relay" ]; then
  echo "RELAY NOT SET UP: no .relay file here or in a parent folder. The user can run /relay:setup."
  extras "$@"
  exit 0
fi
cd "$dir" || exit 0

# Settings are read as text, never sourced. Paths must stay inside the project.
get() { sed -n "s/^$1=//p" .relay | tr -d '\r' | head -1; }
path() {
  p=$(get "$1"); [ -n "$p" ] || p=$2
  case "/$p/" in //*|*/../*) echo "Ignoring $1=$p in .relay (outside the project); using $2" >&2; p=$2;; esac
  printf '%s\n' "$p"
}
status=$(path status docs/STATUS.md 2>&1 | tail -1)
log=$(path log docs/LOG.md 2>&1 | tail -1)
plans=$(path plans docs/plans 2>&1 | tail -1)
commit=$(get commit); [ "$commit" = yes ] || commit=no

echo "=== settings ==="
echo "root=$dir"; echo "status=$status"; echo "log=$log"; echo "plans=$plans"; echo "commit=$commit"

echo; echo "=== status ==="
if [ -f "$status" ]; then
  head -60 "$status"
  n=$(wc -l < "$status"); [ "$n" -gt 60 ] && echo "[cut: $((n)) lines; keep this file under 40]"
else echo "missing: $status"; fi

# Active plan: the first APPROVED one, else the first DRAFT.
plan=
for want in 'APPROVED|IN PROGRESS' DRAFT; do
  for f in "$plans"/*.md; do
    [ -f "$f" ] && grep -qE "^Status: *($want)" "$f" && { plan=$f; break 2; }
  done
done
echo; echo "=== active plan ==="
if [ -z "$plan" ]; then echo "none (the user can run /relay:plan <goal>)"
else
  echo "$plan"
  grep -m1 -E '^Status:' "$plan"
  tr -d '\r' < "$plan" | awk '
    /^- \[[ xX]\] [0-9]+[a-z]?\./ {
      id = $0; sub(/^- \[[ xX]\] /, "", id); sub(/\..*/, "", id)
      if ($0 ~ /^- \[ \]/) { open[id] = 1; nopen++; print substr($0, 1, 400) }
      next
    }
    /^## / { inb = ($0 ~ /^## Batches/); ind = ($0 ~ /^## Decisions/); next }
    ind && NF { dec[++nd] = substr($0, 1, 300) }
    inb && /^[0-9]+[a-z]?\. / { batch[++nb] = $0 }
    END {
      if (nd && nopen) { print "Decisions (binding):"; for (i = 1; i <= nd && i <= 25; i++) print dec[i] }
      if (nd > 25 && nopen) print "[cut: read the rest in the plan]"
      if (!nopen) { print "NEXT BATCH: none, every task is ticked"; exit }
      for (i = 1; i <= nb; i++) {
        list = batch[i]
        if (!sub(/^.*[Tt]asks? /, "", list)) continue
        sub(/:.*/, "", list); gsub(/ *- */, "-", list); gsub(/[,;]/, " ", list)
        m = split(list, w, " ")
        for (j = 1; j <= m; j++) {
          t = w[j]; sub(/\.$/, "", t)
          if (t in open) { print "NEXT BATCH: " batch[i]; exit }
          if (t ~ /^[0-9]+-[0-9]+$/) {
            split(t, r, "-")
            for (k = r[1] + 0; k <= r[2] + 0; k++) if (k in open) { print "NEXT BATCH: " batch[i]; exit }
          }
        }
      }
      print "NEXT BATCH: no batch lists the open tasks; go by their tags"
    }'
fi

if git rev-parse --git-dir >/dev/null 2>&1; then
  echo; echo "=== git ==="
  git log --oneline -5 2>/dev/null
  git status --short 2>/dev/null | head -15
fi
extras "$@"
exit 0
