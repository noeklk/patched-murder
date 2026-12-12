# mcmurder-tweaks installer for Windows (Modrinth App and Lunar Client).
# Install / update:  irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
# Uninstall:         $env:MCMURDER_UNINSTALL=1; irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
# Other launcher / custom folder: $env:MCMURDER_MODS_DIR='C:\path\to\mods'; irm ... | iex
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

# Collect every mods folder that holds the Wathe jar.
$modsDirs = @()
if ($env:MCMURDER_MODS_DIR) {
    # Manual override: trust the given folder.
    if (-not (Test-Path -LiteralPath $env:MCMURDER_MODS_DIR -PathType Container)) { Say "Dossier introuvable : $env:MCMURDER_MODS_DIR" 'Red'; return }
    $modsDirs = @((Resolve-Path -LiteralPath $env:MCMURDER_MODS_DIR).Path)
} else {
    # Modrinth App: <root>\<profile>\mods (new and old app names)
    $roots = @((Join-Path (Join-Path $env:APPDATA 'ModrinthApp') 'profiles'), (Join-Path (Join-Path $env:APPDATA 'com.modrinth.theseus') 'profiles')) | Where-Object { Test-Path $_ }
    foreach ($r in $roots) {
        Get-ChildItem -Path $r -Directory | ForEach-Object {
            $m = Join-Path $_.FullName 'mods'
            if (Get-ChildItem -Path $m -Filter 'wathe-*.jar' -ErrorAction SilentlyContinue) { $modsDirs += $m }
        }
    }
    # Lunar Client: the mods folder layout depends on the profile (e.g. profiles\<name>\<version>\mods\fabric-<mc>),
    # so search the whole Lunar folder for a Wathe jar inside a mods folder.
    $lunar = @((Join-Path $env:USERPROFILE '.lunarclient'), (Join-Path $env:APPDATA '.lunarclient')) | Where-Object { Test-Path $_ }
    foreach ($l in $lunar) {
        Get-ChildItem -Path $l -Recurse -Depth 8 -File -Force -Filter 'wathe-*.jar' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -like '*\mods\*' } | ForEach-Object { $modsDirs += $_.DirectoryName }
    }
}
$modsDirs = @($modsDirs | Sort-Object -Unique)
if (-not $modsDirs) {
    Say "Aucun profil Harpy Express trouve (Modrinth App ou Lunar Client)." 'Red'
    Say "Installez d'abord le modpack 'The Last Voyage of the Harpy Express' 1.4.1, puis relancez cette commande." 'Red'
    Say "Autre launcher : `$env:MCMURDER_MODS_DIR='C:\chemin\vers\mods'; puis relancez la commande." 'Red'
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

foreach ($mods in $modsDirs) {
    Say ''
    Say "Dossier : $mods" 'Cyan'
    Get-ChildItem -Path $mods -Filter 'mcmurder-tweaks*.jar' -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item $_.FullName -Force; Say "  ancien correctif supprime : $($_.Name)"
    }
    # An older, privately shared build replaced Wathe itself: remove it so only the official Wathe remains.
    $old = Get-ChildItem -Path $mods -Filter 'wathe-*+mcmurder*.jar' -ErrorAction SilentlyContinue
    foreach ($o in $old) { Remove-Item $o.FullName -Force; Say "  ancienne version modifiee de Wathe supprimee : $($o.Name)" }
    $official = Get-ChildItem -Path $mods -Filter 'wathe-*.jar' -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*+mcmurder*' }
    if (-not $official) {
        Say "  ATTENTION : le mod Wathe officiel manque dans ce dossier (Modrinth App : clic droit sur le profil > Repair)." 'Red'
    }
    if ($Uninstall) { Say '  Correctif desinstalle.' 'Green'; continue }
    Copy-Item $tmp (Join-Path $mods $JarName) -Force
    Say "  Correctif installe : $mods\$JarName" 'Green'
}
if ($tmp) { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
Say ''
Say 'Termine ! Relancez le jeu (Modrinth App : Play ; Lunar Client : Launch).' 'Yellow'
