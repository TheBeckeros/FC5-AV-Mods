param([string]$Root = "$env:LOCALAPPDATA\AV-FC5", [switch]$NoLaunch, [string]$Archive, [switch]$InstallerOnly)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$expected = 'EE8FA1745B55E8E5221B97FF716C1DE273C724F1977BA52E13DE96212217BFED'
$homeDir = Join-Path $Root 'FCModInstaller'
$exe = Join-Path $homeDir 'FC5ModInstaller.exe'
$mods = Join-Path $homeDir 'ModifiedFilesFC5'
if ((!$NoLaunch -or (Test-Path -LiteralPath $homeDir)) -and
    (Get-Process -Name FarCry5,FC5ModInstaller,FCModInstaller,DuniaModInstaller -ErrorAction SilentlyContinue)) {
    throw 'Ukonci Far Cry 5 a Mod Installer a spust pripravu znovu.'
}
$items = @{}
if (!$InstallerOnly) {
foreach ($line in (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'SHA256SUMS'))) {
    if ($line -cnotmatch '^([a-f0-9]{64})  packages/(AV [A-Za-z0-9 ._-]+\.a3)$') { throw 'Chybny seznam souboru.' }
    $name = $Matches[2]
    $hash = $Matches[1]
    $src = Join-Path $PSScriptRoot "packages\$name"
    if ((Get-FileHash -LiteralPath $src).Hash -ne $hash) { throw "Chybny soubor $name" }
    $items.Add($name, $hash)
}
if ($items.Count -ne 10) { throw 'Chybi balicky.' }
}
if (!(Test-Path -LiteralPath $exe -PathType Leaf)) {
    if (Test-Path -LiteralPath $homeDir) { throw "Neuplna instalace v $homeDir. Zkontroluj slozku." }
    New-Item -ItemType Directory -Force -Path $Root | Out-Null
    $work = Join-Path $Root ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $work | Out-Null
    if (!$Archive) {
        Write-Host 'Stahuji oficialni Far Cry Mod Installer...'
        $Archive = Join-Path $work 'FCModInstaller.zip'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest 'https://downloads.fcmodding.com/files/FCModInstaller.zip' -UseBasicParsing -OutFile $Archive
    }
    if ((Get-FileHash -LiteralPath $Archive).Hash -ne $expected) { throw 'Zmeneny archiv Mod Installeru. Vyzkousej rucni instalaci podle README.' }
    Expand-Archive -LiteralPath $Archive -DestinationPath $work -Force
    Move-Item -LiteralPath (Join-Path $work 'FCModInstaller') -Destination $homeDir
    $download = Join-Path $work 'FCModInstaller.zip'
    if (Test-Path -LiteralPath $download) { Remove-Item -LiteralPath $download }
    [IO.Directory]::Delete($work)
}
if ($InstallerOnly) { return }
$backup = Join-Path $Root ('Backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
$changed = 0
foreach ($name in $items.Keys) {
    $dest = Join-Path $mods $name
    if (Test-Path -LiteralPath $dest) {
        if ((Get-FileHash -LiteralPath $dest).Hash -eq $items[$name]) { continue }
        New-Item -ItemType Directory -Force -Path $backup | Out-Null
        Copy-Item -LiteralPath $dest -Destination $backup
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "packages\$name") -Destination $dest -Force
    if ((Get-FileHash -LiteralPath $dest).Hash -ne $items[$name]) { throw "Chyba pri kopirovani $name" }
    $changed++
}
Write-Host "Overeno $($items.Count) balicku. Zmeneno $changed. Slozka $homeDir"
if (!$NoLaunch) { Start-Process -FilePath $exe -WorkingDirectory $homeDir }
