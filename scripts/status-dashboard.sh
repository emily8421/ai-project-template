#!/usr/bin/env bash
# Template-only notice: This script is ai-project-template maintainer-repo only. It is NOT in
# template-sync.json and does not go downstream with template sync; same-named leftovers in
# derived repos are historical sync mistakes and can be safely deleted (see scripts/README.md S1/S5).
# status-dashboard.sh - bash mirror of status-dashboard.ps1 (TOOL-STATUS-001, one-screen
# read-only maintainer status: version / ledger / observations / session / workspace).
# Red line: read-only; display != authorization. The action card keeps the decision power.
# Default offline, no writes; missing sources degrade, never fail; exit code is always 0.
# Ledger layer reuses check-registry-drift.ps1 via PowerShell when available (single authority).
# Usage: bash scripts/status-dashboard.sh
set -u
cd "$(dirname "$0")/.." || exit 2

echo ''
echo '=== status dashboard (read-only; display != authorization) ==='

# [1] version
if [[ -f VERSION ]]; then
  printf '[1] version      : %s\n' "$(head -n 1 VERSION | tr -d '\r')"
else
  echo '[1] version      : VERSION not found, skipped'
fi

# [2] ledger: reuse check-registry-drift.ps1 (single comparison authority, W-003)
if [[ -f scripts/check-registry-drift.ps1 ]]; then
  if command -v powershell >/dev/null 2>&1; then
    out="$(powershell -NoProfile -File scripts/check-registry-drift.ps1 2>/dev/null)"
    code=$?
    case "$code" in
      0) state='MATCH' ;;
      1) state='DRIFT' ;;
      *) state="ERROR(exit $code)" ;;
    esac
    printf '[2] ledger       : %s (check-registry-drift.ps1)\n' "$state"
    tail_line="$(printf '%s\n' "$out" | tail -n 1 | tr -d '\r')"
    if [[ -n "$tail_line" ]]; then
      printf '    %s\n' "$tail_line"
    fi
  else
    echo '[2] ledger       : powershell not available, skipped (run check-registry-drift.ps1 directly)'
  fi
else
  echo '[2] ledger       : check-registry-drift.ps1 not found, skipped'
fi

# [3] observations: unsummarized local single records (rollup threshold 3)
count_unsummarized() {
  local dir="$1"
  if [[ ! -d "$dir" ]]; then
    echo -1
    return
  fi
  local n=0
  local f
  for f in "$dir"/*.md; do
    [[ -e "$f" ]] || continue
    # Marker-line parsing (v1.83.3): only a marker line starting with "- 汇总状态" counts;
    # body mentions of the marker words must not be counted (first-run false positives).
    local marker
    marker="$(grep -E '^[[:space:]]*-[[:space:]]*汇总状态' "$f" 2>/dev/null | head -n 1)"
    if [[ -n "$marker" && "$marker" == *未汇总* ]]; then
      n=$((n + 1))
    fi
  done
  echo "$n"
}
p="$(count_unsummarized .ai/pitfalls)"
h="$(count_unsummarized .ai/token-hotspots)"
if [[ "$p" -lt 0 ]]; then ptxt='dir missing'; else ptxt="$p"; fi
if [[ "$h" -lt 0 ]]; then htxt='dir missing'; else htxt="$h"; fi
printf '[3] observations : unsummarized pitfalls %s / hotspots %s (rollup threshold: 3)\n' "$ptxt" "$htxt"

# [4] session handoff (State line shown as-is; recommended-next-action line intentionally not copied)
if [[ -f .ai/session-handoff.md ]]; then
  updated="$(grep -c '^- Updated at:' .ai/session-handoff.md)"
  ckpts="$(grep -c '^## Latest checkpoint' .ai/session-handoff.md)"
  printf '[4] session      : handoff Updated-at %s / checkpoints %s (rollup threshold: 8-10 / 800-1000 lines)\n' "$updated" "$ckpts"
  grep -m 1 '^- State:' .ai/session-handoff.md | sed 's/^/    action card  : /'
else
  echo '[4] session      : session-handoff.md not found, skipped'
fi

# [5] workspace
dirty="$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
stashes="$(git stash list 2>/dev/null | wc -l | tr -d ' ')"
trees="$(git worktree list 2>/dev/null | wc -l | tr -d ' ')"
printf '[5] workspace    : dirty entries %s / stash %s / worktrees %s\n' "$dirty" "$stashes" "$trees"
branch_line="$(git status --short --branch 2>/dev/null | head -n 1)"
if [[ -n "$branch_line" ]]; then
  printf '    %s\n' "$branch_line"
fi

echo ''
exit 0
