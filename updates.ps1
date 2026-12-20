# Windows PowerShell 5.1. Pin all downloads to a single GitHub commit.
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem
$rawRoot='https://raw.githubusercontent.com/TheBeckeros/FC5-AV-Mods'
function Read-Distribution {
    $headers=@{'User-Agent'='AV-FC5-Launcher';'Cache-Control'='no-cache'}
    $rev=(Invoke-RestMethod -Headers $headers -TimeoutSec 20 -UseBasicParsing -Uri 'https://api.github.com/repos/TheBeckeros/FC5-AV-Mods/commits/main').sha
    if ($rev -cnotmatch '^[a-f0-9]{40}$') { throw 'Neplatná revize GitHubu.' }
    return $rev
}
function Receive-AVPackage {
    param($Rev,$Name,$Temp)
    $asset=[uri]::EscapeDataString($Name)
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 180 -Uri "$rawRoot/$Rev/packages/$asset" -OutFile $Temp
}
function Get-DistributionPlan {
    param($Lines,[string]$Mods)
    $seen=@{}
    foreach ($line in $Lines) {
        if ($line -cnotmatch '^([a-f0-9]{64})  packages/(AV [A-Za-z0-9][A-Za-z0-9 ._-]{0,100}\.a3)$') { throw 'Neplatný seznam SHA256SUMS.' }
        $name=$Matches[2]; $hash=$Matches[1]
        if ($seen.ContainsKey($name)) { throw "Duplicitní balíček $name" }
        $seen[$name]=$true
        $dest=Join-Path $Mods $name
        $old=''
        if (Test-Path -LiteralPath $dest) {
            $info=Get-Item -LiteralPath $dest -Force
            if ($info.PSIsContainer -or ($info.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Neplatný cíl $name" }
            $old=(Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
        }
        $state=if (!$old) {'Nový'} elseif ($old -eq $hash) {'Aktuální'} else {'Změna'}
        [pscustomobject]@{Name=$name;Hash=$hash;Old=$old;State=$state;Dest=$dest}
    }
    if (!$seen.Count) { throw 'Seznam balíčků je prázdný.' }
}
function Assert-InstallerClosed {
    if (Get-Process -Name FarCry5,FC5ModInstaller,FCModInstaller,DuniaModInstaller -ErrorAction SilentlyContinue) {
        throw 'Před aktualizací zavři hru a Mod Installer.'
    }
}
function Install-Distribution {
    param($Changes,[string]$Rev,[string]$Mods)
    Assert-InstallerClosed
    $key=[guid]::NewGuid().ToString('N')
    $backup=Join-Path (Split-Path $Mods) ('Backups\AV-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'-'+$key.Substring(0,6))
    $done=@(); $temps=@{}
    try {
        foreach ($r in $Changes) {
                $tmp=Join-Path $Mods ('.'+[guid]::NewGuid().ToString('N')+'.tmp')
                $temps[$r.Name]=$tmp
                Receive-AVPackage $Rev $r.Name $tmp
                if ((Get-FileHash -LiteralPath $tmp).Hash -ne $r.Hash) { throw "Neshoda SHA-256 u $($r.Name)" }
                $pkg=[IO.Compression.ZipFile]::OpenRead($tmp)
                try {
                    if (!$pkg.GetEntry('info.xml') -and !$pkg.GetEntry('info_replace.xml')) { throw "Neplatný balíček $($r.Name)" }
                } finally { $pkg.Dispose() }
        }
        Assert-InstallerClosed
        foreach ($r in $Changes) {
            if ($r.Old) {
                if ((Get-FileHash -LiteralPath $r.Dest).Hash -ne $r.Old) { throw "Soubor se mezitím změnil. Obnov seznam." }
                [void][IO.Directory]::CreateDirectory($backup)
                [IO.File]::Replace($temps[$r.Name],$r.Dest,(Join-Path $backup $r.Name))
            } else { [IO.File]::Move($temps[$r.Name],$r.Dest) }
            $done+=$r
            if ((Get-FileHash -LiteralPath $r.Dest).Hash -ne $r.Hash) { throw "Chyba zápisu $($r.Name)" }
        }
    } catch {
        $issue=$_.Exception.Message
        foreach ($r in $done) {
            if ($r.Old) { [IO.File]::Copy((Join-Path $backup $r.Name),$r.Dest,$true) }
            elseif ((Get-FileHash -LiteralPath $r.Dest).Hash -eq $r.Hash) { [IO.File]::Delete($r.Dest) }
        }
        throw $issue
    } finally {
        foreach ($tmp in $temps.Values) { [IO.File]::Delete($tmp) }
    }
}
function Invoke-AVUpdate {
    param([string]$Folder,[string]$Mode)
    $mods=Join-Path $Folder 'ModifiedFilesFC5'
    if (!(Test-Path -LiteralPath (Join-Path $Folder 'FC5ModInstaller.exe') -PathType Leaf) -or
        !(Test-Path -LiteralPath $mods -PathType Container)) { throw 'Vyber složku s FC5ModInstaller.exe a ModifiedFilesFC5.' }
    $rev=Read-Distribution
    $manifest=Invoke-WebRequest -UseBasicParsing -TimeoutSec 20 -Uri "$rawRoot/$rev/SHA256SUMS"
    $lines=([Text.Encoding]::UTF8.GetString($manifest.RawContentStream.ToArray())).TrimEnd() -split '\r?\n'
    $rows=@(Get-DistributionPlan $lines $mods)
    $changes=@($rows | Where-Object {$_.Old -ne $_.Hash})
    $count=0
    if ($Mode -eq 'Apply' -and $changes.Count) {
        Install-Distribution $changes $rev $mods
        $count=$changes.Count
        $rows=@(Get-DistributionPlan $lines $mods)
    }
    [pscustomobject]@{Rows=$rows;Changed=$count;Pending=($changes.Count-$count);Rev=$rev.Substring(0,8)}
}
