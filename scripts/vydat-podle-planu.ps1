<#
.SYNOPSIS
  Vydá články podle scripts/plan-vydani.txt (spouští úloha Plánovače „Portfolio-Vydani“ denně v 7:00).

.DESCRIPTION
  Vezme všechny články z plánu s datem <= -Datum, které v repu nemají status: published, a pustí na ně
  vydat-clanky.ps1 -Deploy (build v kopii, kontroly, wrangler, ověření 200 na www, zápis do repa).
  Výsledek zapíše do logu a ukáže notifikaci Windows. Commit ani push nedělá.
  -Nanecisto: totéž bez nasazení (simulace dne -Datum, repo beze změny).

.EXAMPLE
  pwsh -File scripts\vydat-podle-planu.ps1
  pwsh -File scripts\vydat-podle-planu.ps1 -Datum 2027-01-05 -Nanecisto
#>
param([string]$Datum = (Get-Date -Format 'yyyy-MM-dd'), [switch]$Nanecisto)
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$LogDir = Join-Path $env:LOCALAPPDATA 'portfolio-vydani'
New-Item -ItemType Directory -Force $LogDir | Out-Null
$log = Join-Path $LogDir ("{0}_{1}{2}.log" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'), $Datum, ($(if ($Nanecisto) { '_nanecisto' } else { '' })))

function Toast($titulek, $text) {
  if ($Nanecisto) { return }
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'toast.ps1') $titulek $text
}

$den = [datetime]::ParseExact($Datum, 'yyyy-MM-dd', $null)
$slugy = @()
foreach ($r in Get-Content (Join-Path $PSScriptRoot 'plan-vydani.txt') -Encoding utf8) {
  if ($r -match '^\s*#' -or -not $r.Trim()) { continue }
  $d, $rest = $r.Trim() -split '\s+'
  if ([datetime]::ParseExact($d, 'yyyy-MM-dd', $null) -gt $den) { continue }
  foreach ($s in $rest) {
    $md = Join-Path $Repo "content/articles/$s.md"
    if (-not (Test-Path $md)) { $slugy += $s; continue }   # chybějící soubor nahlásí vydat-clanky.ps1
    # Select-String -Quiet: true, když některý řádek frontmatteru je status: published. (Dřív -notmatch nad polem řádků vracel vždy něco, takže se znovu vydávaly i vydané články.)
    if (-not (Get-Content $md -Encoding utf8 -TotalCount 30 | Select-String -Pattern '^status:\s*published' -Quiet)) { $slugy += $s }
  }
}
"=== $(Get-Date -Format s) datum=$Datum nanecisto=$Nanecisto slugy=$($slugy -join ' ')" | Out-File $log -Encoding utf8
if (-not $slugy) { 'Nic k vydání.' | Out-File $log -Append -Encoding utf8; exit 0 }

$argy = @('-NoProfile', '-File', (Join-Path $PSScriptRoot 'vydat-clanky.ps1')) + $slugy
if (-not $Nanecisto) { $argy += '-Deploy' }
& pwsh @argy *>&1 | ForEach-Object { "$_" } | Out-File $log -Append -Encoding utf8
$rc = $LASTEXITCODE
if ($rc -ne 0) {
  # 3. 12. 2026: build jednou spadl na stažení písma z Google Fonts (next/font). Výpadek sítě = zkusit ještě jednou.
  "=== pokus 1 rc=$rc, druhý pokus za 2 minuty" | Out-File $log -Append -Encoding utf8
  Start-Sleep -Seconds 120
  & pwsh @argy *>&1 | ForEach-Object { "$_" } | Out-File $log -Append -Encoding utf8
  $rc = $LASTEXITCODE
}
"=== konec $(Get-Date -Format s) rc=$rc" | Out-File $log -Append -Encoding utf8

if ($rc -eq 0) {
  Toast 'Články jsou na webu' ("Vydáno: " + ($slugy -join ', ') + ". Commit a push udělá Claude, až o něj požádáš.")
} else {
  $duvod = (Get-Content $log -Encoding utf8 | Where-Object { $_ -match 'STOP:' } | Select-Object -Last 1)
  Toast 'Vydání článků selhalo' ("$($slugy -join ', '): $duvod Řekni Claudovi: vydej články. Log: $log")
}
exit $rc
