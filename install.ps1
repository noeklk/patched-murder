# mcmurder-tweaks installer for Windows (Modrinth App).
# Install / update:  irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
# Uninstall:         $env:MCMURDER_UNINSTALL=1; irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
$Uninstall = ($env:MCMURDER_UNINSTALL -eq '1')
$env:MCMURDER_UNINSTALL = $null

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 on older systems does not enable TLS 1.2 by default (required by GitHub).
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
$Repo     = 'noeklk/patched-murder'
$JarName  = 'mcmurder-tweaks.jar'
$JarUrl   = "https://github.com/$Repo/releases/latest/download/$JarName"
$ShaUrl   = "$JarUrl.sha256"

function Say($msg, $color = 'Gray') { Write-Host $msg -ForegroundColor $color }

Say ''
Say '=== Harpy Express - correctif mcmurder-tweaks ===' 'Yellow'

# Modrinth App profile folders (new and old app names)
$roots = @((Join-Path (Join-Path $env:APPDATA 'ModrinthApp') 'profiles'), (Join-Path (Join-Path $env:APPDATA 'com.modrinth.theseus') 'profiles')) | Where-Object { Test-Path $_ }
$profiles = foreach ($r in $roots) {
    Get-ChildItem -Path $r -Directory | Where-Object { Get-ChildItem -Path (Join-Path $_.FullName 'mods') -Filter 'wathe-*.jar' -ErrorAction SilentlyContinue }
}
if (-not $profiles) {
    Say "Aucun profil Harpy Express trouve dans le Modrinth App." 'Red'
    Say "Installez d'abord le modpack 'The Last Voyage of the Harpy Express' 1.4.1, puis relancez cette commande." 'Red'
    return
}

$tmp = $null
if (-not $Uninstall) {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) $JarName
    Say "Telechargement de $JarName ..."
    Invoke-WebRequest -UseBasicParsing -Uri $JarUrl -OutFile $tmp
    $shaFile = "$tmp.sha256"
    Invoke-WebRequest -UseBasicParsing -Uri $ShaUrl -OutFile $shaFile
    $expected = ((Get-Content -Raw -Path $shaFile) -split '\s+')[0].Trim().ToLower()
    Remove-Item $shaFile -Force -ErrorAction SilentlyContinue
    $actual = (Get-FileHash -Algorithm SHA256 -Path $tmp).Hash.ToLower()
    if ($expected -ne $actual) { Remove-Item $tmp -Force; throw "Fichier corrompu (SHA-256 different). Reessayez plus tard." }
    Say 'Fichier verifie (SHA-256 OK).' 'Green'
}

foreach ($p in $profiles) {
    $mods = Join-Path $p.FullName 'mods'
    Say ''
    Say "Profil : $($p.Name)" 'Cyan'
    Get-ChildItem -Path $mods -Filter 'mcmurder-tweaks*.jar' -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item $_.FullName -Force; Say "  ancien correctif supprime : $($_.Name)"
    }
    # An older, privately shared build replaced Wathe itself: remove it so only the official Wathe remains.
    $old = Get-ChildItem -Path $mods -Filter 'wathe-*+mcmurder*.jar' -ErrorAction SilentlyContinue
    foreach ($o in $old) { Remove-Item $o.FullName -Force; Say "  ancienne version modifiee de Wathe supprimee : $($o.Name)" }
    $official = Get-ChildItem -Path $mods -Filter 'wathe-*.jar' -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*+mcmurder*' }
    if (-not $official) {
        Say "  ATTENTION : le mod Wathe officiel manque. Dans le Modrinth App : clic droit sur le profil > Repair." 'Red'
    }
    if ($Uninstall) { Say '  Correctif desinstalle.' 'Green'; continue }
    Copy-Item $tmp (Join-Path $mods $JarName) -Force
    Say "  Correctif installe : mods\$JarName" 'Green'
}
if ($tmp) { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
Say ''
Say 'Termine ! Relancez le jeu depuis le Modrinth App (Play).' 'Yellow'
