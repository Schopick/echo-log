<#
.SYNOPSIS
  Echo Log on KUBIK: keeps one JSON file and one PDF report per ride.

.DESCRIPTION
  Put Echo Log backups (in the app: Settings > Export backup) or single-ride JSON files in .\inbox.
  The script then:
    1. splits them into .\rides\json\<date>_<time>_<id>.json, one file per ride (demo rides are
       skipped), and moves each inbox file to .\inbox\done (or .\inbox\skipped if it holds no rides);
    2. makes .\rides\pdf\<date>_<time>_<id>.pdf for every ride that has no PDF yet (or whose JSON
       is newer), by opening Echo Log's printable report in Microsoft Edge without a window and
       printing it to PDF.
  Needs only Windows PowerShell 5.1 and Edge. Echo Log's index.html must sit next to this script.
  Nothing is deleted. A log is kept in .\rides\make-reports.log.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File make-reports.ps1
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File make-reports.ps1 -Force    # rebuild every PDF
#>
param(
  [string]$Root = $PSScriptRoot,
  [switch]$Force,
  [string]$Browser = '',
  [string[]]$ExtraArgs = @()
)
$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 can write arrays as {"value":[...],"Count":n} in ConvertTo-Json; this stops that.
Remove-TypeData System.Array -ErrorAction SilentlyContinue

$app     = Join-Path $Root 'index.html'
$inbox   = Join-Path $Root 'inbox'
$done    = Join-Path $inbox 'done'
$skipped = Join-Path $inbox 'skipped'
$ridesDir = Join-Path $Root 'rides'
$jsonDir = Join-Path $ridesDir 'json'
$pdfDir  = Join-Path $ridesDir 'pdf'
$setFile = Join-Path $ridesDir 'settings.json'
$log     = Join-Path $ridesDir 'make-reports.log'
$work    = Join-Path ([IO.Path]::GetTempPath()) 'echolog-report'
foreach ($d in $inbox, $done, $skipped, $ridesDir, $jsonDir, $pdfDir, $work) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
$utf8 = New-Object Text.UTF8Encoding $false
function Say([string]$msg) {
  $line = '{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $msg
  Write-Host $line
  [IO.File]::AppendAllText($log, $line + [Environment]::NewLine, $utf8)
}

if (-not $Browser) {
  $Browser = @(
    (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
    (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe')
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Browser) { throw 'Microsoft Edge not found. Pass -Browser with the path to msedge.exe or chrome.exe.' }
if (-not (Test-Path $app)) { throw "Echo Log's index.html is not next to this script ($app)." }

# ---- 1. inbox -> one JSON file per ride ----
$changed = 0
foreach ($f in @(Get-ChildItem -Path $inbox -Filter *.json -File)) {
  try { $data = [IO.File]::ReadAllText($f.FullName, $utf8) | ConvertFrom-Json }
  catch { Say "Skipped $($f.Name): not readable JSON ($($_.Exception.Message))"; Move-Item -Force -Path $f.FullName -Destination (Join-Path $skipped $f.Name); continue }
  if ($data.settings) { [IO.File]::WriteAllText($setFile, ($data.settings | ConvertTo-Json -Compress), $utf8) }
  if ($data.rides) { $rides = @($data.rides) }
  elseif ($data.ride) { $rides = @($data.ride) }
  elseif ($data.id -and $data.samples) { $rides = @($data) }
  else { Say "Skipped $($f.Name): no rides in it"; Move-Item -Force -Path $f.FullName -Destination (Join-Path $skipped $f.Name); continue }
  foreach ($r in $rides) {
    if ($r.demo -or -not $r.id -or -not $r.samples) { continue }
    $start = [DateTimeOffset]::FromUnixTimeMilliseconds([int64]$r.start).ToLocalTime()
    $name = '{0}_{1}' -f $start.ToString('yyyy-MM-dd_HHmm'), ($r.id -replace '[^A-Za-z0-9_-]', '')
    $out = Join-Path $jsonDir "$name.json"
    $json = $r | ConvertTo-Json -Depth 40 -Compress
    if (-not (Test-Path $out) -or [IO.File]::ReadAllText($out, $utf8) -ne $json) {
      [IO.File]::WriteAllText($out, $json, $utf8)
      $changed++
      Say "Ride saved: $name.json"
    }
  }
  Move-Item -Force -Path $f.FullName -Destination (Join-Path $done $f.Name)
}

# ---- 2. a PDF for every ride that needs one ----
$appHtml = [IO.File]::ReadAllText($app, $utf8)
$settingsJson = if (Test-Path $setFile) { [IO.File]::ReadAllText($setFile, $utf8) } else { '{}' }
$onWindows = ($PSVersionTable.PSVersion.Major -le 5) -or $IsWindows
$made = 0; $failed = 0
foreach ($j in @(Get-ChildItem -Path $jsonDir -Filter *.json -File | Sort-Object Name)) {
  $pdf = Join-Path $pdfDir ($j.BaseName + '.pdf')
  if (-not $Force -and (Test-Path $pdf) -and (Get-Item $pdf).LastWriteTime -ge $j.LastWriteTime) { continue }
  $rideJson = [IO.File]::ReadAllText($j.FullName, $utf8)
  $ghostJson = 'null'
  $ride = $rideJson | ConvertFrom-Json
  if ($ride.ghost -and $ride.ghost.id) {
    $g = Get-ChildItem -Path $jsonDir -Filter ('*_' + ($ride.ghost.id -replace '[^A-Za-z0-9_-]', '') + '.json') -File | Select-Object -First 1
    if ($g) { $ghostJson = [IO.File]::ReadAllText($g.FullName, $utf8) }
  }
  # The ride goes into the page as a script; "</" is escaped so it can't end the script early.
  $payload = ('{"ride":' + $rideJson + ',"ghost":' + $ghostJson + ',"settings":' + $settingsJson + '}').Replace('</', '<\/')
  $html = $appHtml.Replace('<head>', "<head>`n<script>window.ECHO_REPORT = $payload;</script>")
  $page = Join-Path $work 'ride.html'
  $tmpPdf = Join-Path $work 'ride.pdf'
  [IO.File]::WriteAllText($page, $html, $utf8)
  if (Test-Path $tmpPdf) { Remove-Item -Force $tmpPdf }
  $argv = @('--headless=new', '--disable-gpu', '--no-first-run', '--no-pdf-header-footer',
    '--virtual-time-budget=10000', '--force-device-scale-factor=2',
    ('--user-data-dir=' + (Join-Path $work 'profile')), ('--print-to-pdf=' + $tmpPdf)) + $ExtraArgs + @((New-Object System.Uri $page).AbsoluteUri)
  $argv = $argv | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }
  $sp = @{ FilePath = $Browser; ArgumentList = $argv; PassThru = $true }
  if ($onWindows) { $sp.WindowStyle = 'Hidden' }
  $p = Start-Process @sp
  if (-not $p.WaitForExit(120000)) { try { $p.Kill() } catch { } }
  Start-Sleep -Milliseconds 300
  if ((Test-Path $tmpPdf) -and (Get-Item $tmpPdf).Length -gt 1000) {
    Move-Item -Force -Path $tmpPdf -Destination $pdf
    $made++
    Say "PDF made: $($j.BaseName).pdf"
  } else {
    $failed++
    Say "FAILED: no PDF for $($j.BaseName)"
  }
}
Say ('Done: {0} rides new or changed, {1} PDFs made, {2} failed.' -f $changed, $made, $failed)
