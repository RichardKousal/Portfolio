<#
.SYNOPSIS
  Vydá schválené články z content/articles na richardkousal.com (Cloudflare Pages, projekt richard-kousal-portfolio).

.DESCRIPTION
  1. Zkopíruje repo do C:\tmp\pf-build a v kopii u zadaných slugů smaže blok ❓ pod frontmatterem a nastaví status: published.
  2. Spustí check_articles (skill clanek-web) s --http nad kopií; vydané články musí mít broken:- a na-koncept:-.
  3. V kopii postaví statický web stejně jako migrační kopie z 30. 11. 2026
     (next.config s output: export, prepare-static, build-cv, prepare-cloudflare, _worker.js přes esbuild).
  4. Ověří výstup: stránky vydávaných článků existují, nejsou v nich poznámky pro autora, koncepty ve výstupu nejsou,
     _routes.json má jen /, /api/generate-cv a /api/generate-cv/.
  5. Jen s -Deploy nahraje cloudflare/ přes wrangler pages deploy (--branch main = produkce), ověří
     https://www.richardkousal.com/cs/articles/<slug> = 200 a teprve pak stejnou úpravu článků zapíše do repa.
  Bez -Deploy jde o zkoušku nanečisto: repo se nemění. Commit ani push skript nedělá.

.EXAMPLE
  pwsh -File scripts\vydat-clanky.ps1 qa-brain mapa-aplikace zatezovy-test-bez-technickych-slov
  pwsh -File scripts\vydat-clanky.ps1 qa-brain mapa-aplikace zatezovy-test-bez-technickych-slov -Deploy
#>
[CmdletBinding(PositionalBinding = $false)]
param(
  [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)][string[]]$Slugs,
  [switch]$Deploy,
  [string]$BuildDir = 'C:\tmp\pf-build'
)
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Migration = 'C:\Users\Richa\Development\Booking scraper\output\hosting-migration-20261130\portfolio'
$Check = 'C:\Users\Richa\.claude\skills\clanek-web\scripts\check_articles.cjs'
$Creds = Join-Path $HOME '.codex\private\hosting-migration\cloudflare.json'
$ProdSha = '279ecbc2d74f6ee9969c866f88fdef183a3f4848'
$Project = 'richard-kousal-portfolio'
$Wrangler = 'wrangler@4.169.1'
$Esbuild = 'esbuild@0.28.2'
# Soubory, které migrační kopie upravila pro statický export. Přepíšou se jen tehdy, když je repo od produkčního commitu nezměnilo.
$Adapted = @('next.config.mjs', 'package.json', 'src/app/[locale]/about/page.tsx', 'src/app/[locale]/layout.tsx',
  'src/app/[locale]/page.tsx', 'src/app/lib/analytics.ts', 'src/app/manifest.ts', 'src/app/robots.ts', 'src/app/sitemap.ts')
$Removed = @('src/app/[locale]/[...rest]', 'src/app/api/generate-cv/route.ts', 'src/middleware.ts')

function Step($t) { Write-Host "`n== $t" -ForegroundColor Cyan }
function Fail($t) { Write-Host "STOP: $t" -ForegroundColor Red; exit 1 }

if (-not [IO.Path]::IsPathRooted($BuildDir)) { Fail "BuildDir musí být absolutní cesta: $BuildDir" }
$BuildDir = [IO.Path]::GetFullPath($BuildDir)
if ($BuildDir.StartsWith([IO.Path]::GetFullPath($Repo), [StringComparison]::OrdinalIgnoreCase)) { Fail "BuildDir nesmí být uvnitř repa: $BuildDir" }
foreach ($s in $Slugs) { if (-not (Test-Path (Join-Path $Repo "content/articles/$s.md"))) { Fail "článek $s.md neexistuje" } }

Step 'Kontrola, že statické úpravy z migrace sedí na repo'
foreach ($f in $Adapted + $Removed) {
  git -C $Repo diff --quiet $ProdSha -- ":(literal)$f" 2>$null
  if ($LASTEXITCODE -ne 0) { Fail "$f se od produkčního commitu změnil; statickou úpravu z migrace je potřeba převést ručně" }
}

Step "Build kopie v $BuildDir"
if (Test-Path $BuildDir) {
  $junction = Join-Path $BuildDir 'node_modules'
  if (Test-Path $junction) { cmd /c rmdir "$junction" | Out-Null }   # junction smazat bez obsahu
  Remove-Item -Recurse -Force $BuildDir
}
New-Item -ItemType Directory -Force $BuildDir | Out-Null
$files = git -C $Repo -c core.quotepath=off ls-files -co --exclude-standard | Where-Object { $_ -notmatch '(^|/)\.env' }
foreach ($f in $files) {
  $src = Join-Path $Repo $f; $dst = Join-Path $BuildDir $f
  if (-not (Test-Path -LiteralPath $src)) { continue }   # smazané, ale ještě sledované soubory
  New-Item -ItemType Directory -Force (Split-Path -Parent $dst) | Out-Null
  Copy-Item -LiteralPath $src -Destination $dst -Force
}
foreach ($f in $Adapted) { Copy-Item -LiteralPath (Join-Path $Migration $f) -Destination (Join-Path $BuildDir $f) -Force }
foreach ($f in $Removed) { $p = Join-Path $BuildDir $f; if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force } }
foreach ($d in 'scripts', 'cloudflare-source', 'public/api') {
  $target = Join-Path $BuildDir $d
  New-Item -ItemType Directory -Force $target | Out-Null
  Copy-Item -Recurse -Force (Join-Path (Join-Path $Migration $d) '*') $target   # obsah, ne vnořená složka
}
foreach ($f in '_headers', '_redirects') { Copy-Item -Force (Join-Path $Migration "public/$f") (Join-Path $BuildDir "public/$f") }
# Šablona stránky článku = aktuální stránka z repa (obsah, poznámka pro autora skrytá, patička). prepare-static ji kopíruje na místo routy.
Copy-Item -LiteralPath (Join-Path $Repo 'src/app/[locale]/articles/[slug]/page.tsx') -Destination (Join-Path $BuildDir 'scripts/templates/article-page.tsx') -Force
$apiDir = Join-Path $BuildDir 'src/app/api'
if ((Test-Path $apiDir) -and -not (Get-ChildItem -Recurse -File $apiDir)) { Remove-Item -Recurse -Force $apiDir }
cmd /c mklink /J "$(Join-Path $BuildDir 'node_modules')" "$(Join-Path $Repo 'node_modules')" | Out-Null

Step "Vydání v kopii: $($Slugs -join ', ')"
$publishJs = @'
const fs = require('fs'), path = require('path');
const [dir, ...slugs] = process.argv.slice(2);
for (const slug of slugs) {
  const f = path.join(dir, slug + '.md');
  let s = fs.readFileSync(f, 'utf8').replace(/\r\n/g, '\n');
  const m = s.match(/^---\n[\s\S]*?\n---\n/);
  if (!m) throw new Error('no frontmatter: ' + f);
  let fm = m[0], body = s.slice(fm.length);
  if (!/^status:\s*\S+/m.test(fm)) throw new Error('no status: ' + f);
  fm = fm.replace(/^status:\s*\S+/m, 'status: published');
  const lines = body.split('\n'); let i = 0, removed = 0;
  while (i < lines.length && lines[i].trim() === '') i++;
  if (lines[i] && lines[i].startsWith('> **\u2753')) {
    while (i < lines.length && lines[i].startsWith('>')) { i++; removed++; }
    while (i < lines.length && lines[i].trim() === '') i++;
    body = lines.slice(i).join('\n');
  }
  if (body.includes('\u2753')) throw new Error('\u2753 still in body: ' + f);
  fs.writeFileSync(f, fm + '\n' + body.replace(/^\n+/, ''));
  console.log(`${slug}: status published, smazáno ${removed} řádků poznámky pro autora`);
}
'@
$publishFile = Join-Path $env:TEMP 'vydat-clanky-publish.cjs'
Set-Content -Path $publishFile -Value $publishJs -Encoding utf8
node $publishFile (Join-Path $BuildDir 'content/articles') @Slugs
if ($LASTEXITCODE -ne 0) { Fail 'úprava článků selhala' }

Step 'check_articles --http'
$env:PORTFOLIO_ROOT = $BuildDir
$report = node $Check --http
Remove-Item Env:PORTFOLIO_ROOT
$report | ForEach-Object { Write-Host $_ }
$published = @{}
foreach ($line in $report) {
  $parts = $line -split ' \| '
  if ($parts.Count -ge 3 -and $parts[2] -eq 'published') { $published[$parts[0] -replace '\.md$', ''] = $line }
}
foreach ($k in $published.Keys) {
  $l = $published[$k]
  if ($l -notmatch 'broken:- ' -or $l -notmatch 'na-koncept:- ' -or $l -notmatch 'forbidden:- ' -or $l -match 'ext:(?!ok)') { Fail "kontrola článku $k neprošla: $l" }
}


Push-Location $BuildDir
try {
  npm run build
  if ($LASTEXITCODE -ne 0) { Fail 'npm run build selhal' }
  node scripts/prepare-cloudflare.cjs
  if ($LASTEXITCODE -ne 0) { Fail 'prepare-cloudflare selhal' }
  npx --yes $Esbuild cloudflare-source/worker.js --bundle --format=esm --platform=browser --target=es2022 --minify `
    --alias:negotiator=./node_modules/next-intl/node_modules/negotiator/index.js --outfile=cloudflare/_worker.js
  if ($LASTEXITCODE -ne 0) { Fail 'bundle _worker.js selhal' }
} finally { Pop-Location }

Step 'Ověření výstupu cloudflare/'
$cf = Join-Path $BuildDir 'cloudflare'
$routes = Get-Content (Join-Path $cf '_routes.json') -Raw | ConvertFrom-Json
if (($routes.include -join ',') -ne '/,/api/generate-cv,/api/generate-cv/' -or $routes.exclude.Count -ne 0) { Fail '_routes.json neodpovídá schválenému rozsahu' }
if (-not (Test-Path (Join-Path $cf '_worker.js'))) { Fail 'chybí _worker.js' }
$allSlugs = Get-ChildItem (Join-Path $BuildDir 'content/articles') -Filter *.md | ForEach-Object {
  $fm = (Get-Content $_.FullName -Raw -Encoding utf8) -split "`n"
  [pscustomobject]@{ Slug = (($fm | Where-Object { $_ -match '^slug:' } | Select-Object -First 1) -replace '^slug:\s*', '').Trim()
                     Status = (($fm | Where-Object { $_ -match '^status:' } | Select-Object -First 1) -replace '^status:\s*', '').Trim()
                     Type = (($fm | Where-Object { $_ -match '^type:' } | Select-Object -First 1) -replace '^type:\s*', '').Trim() }
}
foreach ($s in $Slugs) {
  $page = Join-Path $cf "cs/articles/$s/index.html"
  if (-not (Test-Path $page)) { Fail "ve výstupu chybí stránka $s" }
  $html = Get-Content $page -Raw -Encoding utf8
  if ($html -match '❓|author-note|Ověřit \(autor\)') { Fail "stránka $s obsahuje poznámku pro autora" }
  foreach ($x in 'sitemap.xml', 'feed.xml') { if (-not ((Get-Content (Join-Path $cf $x) -Raw) -match "articles/$s")) { Fail "$x neobsahuje $s" } }
}
foreach ($d in $allSlugs | Where-Object { $_.Status -ne 'published' }) {
  $hit = Get-ChildItem -Recurse -File $cf -Include *.html, *.xml, *.txt | Select-String -SimpleMatch "articles/$($d.Slug)" -List
  if ($hit) { Fail "koncept $($d.Slug) je ve výstupu: $($hit[0].Path)" }
}
$count = (Get-ChildItem -Recurse -File $cf).Count
Write-Host "OK: $count souborů v $cf; vydávané stránky existují, koncepty ve výstupu nejsou." -ForegroundColor Green

if (-not $Deploy) {
  Write-Host "`nNanečisto hotovo, repo beze změny. Nasazení: stejný příkaz s -Deploy." -ForegroundColor Yellow
  exit 0
}

Step "Nasazení na Cloudflare Pages ($Project, větev main = produkce)"
if (-not (Test-Path $Creds)) { Fail "chybí přístup ke Cloudflare ($Creds); spusť nejdřív connect-cloudflare.py ve vlastním terminálu" }
$auth = Get-Content $Creds -Raw | ConvertFrom-Json
$env:CLOUDFLARE_API_TOKEN = $auth.api_token
$env:CLOUDFLARE_ACCOUNT_ID = $auth.account_id
$env:WRANGLER_SEND_METRICS = 'false'
$env:CI = 'true'
try {
  Push-Location $BuildDir
  npx --yes $Wrangler pages deploy cloudflare --project-name $Project --branch main --commit-dirty=true
  if ($LASTEXITCODE -ne 0) { Fail 'wrangler pages deploy selhal' }
} finally {
  Pop-Location
  Remove-Item Env:CLOUDFLARE_API_TOKEN, Env:CLOUDFLARE_ACCOUNT_ID -ErrorAction SilentlyContinue
}

Step 'Ověření produkce'
foreach ($s in $Slugs) {
  $url = "https://www.richardkousal.com/cs/articles/$s/"
  $code = 0
  for ($i = 0; $i -lt 10; $i++) {
    $code = [int](curl.exe -s -o NUL -w '%{http_code}' -L $url)
    if ($code -eq 200) { break }
    Start-Sleep -Seconds 15
  }
  if ($code -ne 200) { Fail "$url vrací $code" }
  $body = curl.exe -s -L $url
  if ($body -match '❓|author-note') { Fail "$url obsahuje poznámku pro autora" }
  Write-Host "200 $url" -ForegroundColor Green
}
Step 'Zápis vydání do repa'
node $publishFile (Join-Path $Repo 'content/articles') @Slugs
if ($LASTEXITCODE -ne 0) { Fail 'web je nasazený, ale zápis do repa selhal: oprav články ručně' }
Write-Host "`nVydáno. Commit a push článků udělej zvlášť (README a HOSTING-CLOUDFLARE.md nech mimo)." -ForegroundColor Yellow
