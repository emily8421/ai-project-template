# Template-only notice: This script is ai-project-template maintainer-repo only. It is NOT in
# template-sync.json and does not go downstream with template sync; same-named leftovers in
# derived repos are historical sync mistakes and can be safely deleted (see scripts/README.md S1/S5).
# status-dashboard.ps1 - one-screen read-only maintainer status aggregation (TOOL-STATUS-001).
# Proposal: TEMPLATE-UPGRADE-status-dashboard.md (2026-12-01 launcher dogfood review point:
# W-001 explicit-exemption branch, W-002 template-repo-only, W-003 reuse ledger tool, W-004 patch).
# Layers: [1] version  [2] ledger (reuses check-registry-drift.ps1 output, never re-compares)
#         [3] observations  [4] session handoff  [5] git workspace.
# Red line: read-only; display != authorization (same as launcher). The action card keeps the
# decision power: anything shown here is not an approval to act. Default offline, no writes.
# Data sources are existing files / existing tool output only; missing sources degrade, never fail.
# ASCII-only source on purpose: Chinese reaches the panel only through data pass-through
# (registry summary, handoff lines) - same encoding strategy as menu-launcher.ps1.
# Usage: powershell -NoProfile -File scripts\status-dashboard.ps1
# Exit code: 0 always (advisory display; ledger authority stays with check-registry-drift.ps1).
param()

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$root = Split-Path -Parent $PSScriptRoot
Write-Host ''
Write-Host '=== status dashboard (read-only; display != authorization) ==='

# [1] version layer: this repo VERSION (derived-repo versions come from the ledger layer below).
$versionPath = Join-Path $root 'VERSION'
if (Test-Path -LiteralPath $versionPath -PathType Leaf) {
    $version = Get-Content -LiteralPath $versionPath -Encoding UTF8 | Select-Object -First 1
    if ($null -eq $version) { $version = 'n/a' } else { $version = ('{0}' -f $version).Trim() }
    Write-Host ("[1] version      : {0}" -f $version)
} else {
    Write-Host '[1] version      : VERSION not found, skipped'
}

# [2] ledger layer: reuse TOOL-GOV-001 check-registry-drift.ps1 (single comparison authority, W-003).
$driftTool = Join-Path $PSScriptRoot 'check-registry-drift.ps1'
if (Test-Path -LiteralPath $driftTool -PathType Leaf) {
    $out = & $driftTool 2>&1
    $code = $LASTEXITCODE
    $state = if ($code -eq 0) { 'MATCH' } elseif ($code -eq 1) { 'DRIFT' } else { ('ERROR(exit {0})' -f $code) }
    Write-Host ("[2] ledger       : {0} (check-registry-drift.ps1)" -f $state)
    if ($out.Count -ge 1) {
        $tail = ('{0}' -f $out[$out.Count - 1]).Trim()
        if ($tail) { Write-Host ("    {0}" -f $tail) }
    }
} else {
    Write-Host '[2] ledger       : check-registry-drift.ps1 not found, skipped'
}

# [3] observation layer: unsummarized local single records (rollup threshold 3, session-rules 4.2/4.3).
# Marker-line parsing (v1.83.3): only a marker line starting with "- " + hui-zong-zhuang-tai
# counts; body text mentioning the marker words must not be counted (first-run false positives:
# rollup-task records quote the words in prose and were miscounted).
# The Chinese markers are built from char codes so this source stays ASCII-only.
$zt = [string]::Join('', @([char]0x6C47, [char]0x603B, [char]0x72B6, [char]0x6001))  # hui-zong zhuang-tai
$wz = [string]::Join('', @([char]0x672A, [char]0x6C47, [char]0x603B))                # wei hui-zong
$markerPrefix = '- ' + $zt
function Count-Unsummarized([string]$dirPath) {
    if (-not (Test-Path -LiteralPath $dirPath)) { return -1 }
    $n = 0
    Get-ChildItem -LiteralPath $dirPath -Filter '*.md' -File | ForEach-Object {
        $lines = [System.IO.File]::ReadAllLines($_.FullName, [System.Text.Encoding]::UTF8)
        $marker = $lines | Where-Object { ('{0}' -f $_).TrimStart().StartsWith($markerPrefix) } | Select-Object -First 1
        if ($null -ne $marker -and ('{0}' -f $marker).Contains($wz)) { $n++ }
    }
    return $n
}
$p = Count-Unsummarized (Join-Path $root '.ai\pitfalls')
$h = Count-Unsummarized (Join-Path $root '.ai\token-hotspots')
$pTxt = if ($p -lt 0) { 'dir missing' } else { '{0}' -f $p }
$hTxt = if ($h -lt 0) { 'dir missing' } else { '{0}' -f $h }
Write-Host ("[3] observations : unsummarized pitfalls {0} / hotspots {1} (rollup threshold: 3)" -f $pTxt, $hTxt)

# [4] session layer: handoff action-card State line + rollup counters (session-rules 6.1).
# The State line is shown as-is; the recommended-next-action line is intentionally NOT copied.
$handoffPath = Join-Path $root '.ai\session-handoff.md'
if (Test-Path -LiteralPath $handoffPath -PathType Leaf) {
    $lines = Get-Content -LiteralPath $handoffPath -Encoding UTF8
    $updated = ($lines | Where-Object { $_ -like '- Updated at:*' }).Count
    $ckpts = ($lines | Where-Object { $_ -like '## Latest checkpoint*' }).Count
    $stateLine = $lines | Where-Object { $_ -like '- State:*' } | Select-Object -First 1
    Write-Host ("[4] session      : handoff Updated-at {0} / checkpoints {1} (rollup threshold: 8-10 / 800-1000 lines)" -f $updated, $ckpts)
    if ($null -ne $stateLine) { Write-Host ("    action card  : {0}" -f ('{0}' -f $stateLine).Trim()) }
} else {
    Write-Host '[4] session      : session-handoff.md not found, skipped'
}

# [5] workspace layer.
$branchLine = ''
$dirty = 0
$stashes = 0
$trees = 1
try { $branchLine = (git status --short --branch 2>$null | Select-Object -First 1) } catch { }
try { $dirty = @(git status --porcelain 2>$null).Count } catch { }
try { $stashes = @(git stash list 2>$null).Count } catch { }
try { $trees = @(git worktree list 2>$null).Count } catch { }
Write-Host ("[5] workspace    : dirty entries {0} / stash {1} / worktrees {2}" -f $dirty, $stashes, $trees)
if ($branchLine) { Write-Host ("    {0}" -f ('{0}' -f $branchLine).Trim()) }

Write-Host ''
exit 0
