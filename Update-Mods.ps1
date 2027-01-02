# Installs and updates josh-tf's Satisfactory mods from their GitHub releases.
# Edit the settings below, close the game, then double-click Update-Mods.bat.

# ---------------------------------- Settings ----------------------------------

# The folder that contains "FactoryGame". In Steam: right-click Satisfactory > Manage > Browse local files.
$GameFolder = 'C:\Program Files (x86)\Steam\steamapps\common\Satisfactory'

# $true = install it and keep it up to date. $false = leave it alone (nothing is ever removed).
$Mods = [ordered]@{
    Cladding          = $true
    FactoryVibecoder  = $false  # An AI in your factory. Off unless you want it.
    Hyperbelt         = $true
    Hyperdepot        = $true
    Hyperdrones       = $true
    Hypermachines     = $true
    Hypermonitors     = $true
    Hyperpipes        = $true
    Hyperspawner      = $true
    Hyperstorage      = $true
    Hypertool         = $true
    Hypertrains       = $true
    Hypertweaks       = $true
    TeleportLogistics = $true
}

# ------------------------------------------------------------------------------

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'  # Hides PowerShell's own progress bars: we draw ours.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

if (-not $selfUpdated) {
Write-Host @'
    __  ___          __        __  __          __      __
   /  |/  /___  ____/ /____   / / / /___  ____/ /___ _/ /____  _____
  / /|_/ / __ \/ __  / ___/  / / / / __ \/ __  / __ `/ __/ _ \/ ___/
 / /  / / /_/ / /_/ (__  )  / /_/ / /_/ / /_/ / /_/ / /_/  __/ /
/_/  /_/\____/\__,_/____/   \____/ .___/\__,_/\__,_/\__/\___/_/
                                /_/
'@ -ForegroundColor DarkYellow
Write-Host "  Satisfactory mods by josh-tf  |  github.com/josh-tf`n" -ForegroundColor DarkGray
}

function Stop-Updater($Message) { Write-Host "  $Message" -ForegroundColor Red; exit 1 }

# Each mod has one line, redrawn in place. The padding wipes what was there before.
function Write-Mod($Mod, $Text, $Color = 'Gray', [switch]$Working) {
    if ($Working -and [Console]::IsOutputRedirected) { return }
    Write-Host "`r  $($Mod.PadRight(19))" -NoNewline
    Write-Host $Text.PadRight(52) -ForegroundColor $Color -NoNewline:$Working
}

function Write-Bar($Mod, $Done, $Total) {
    if ([Console]::IsOutputRedirected) { return }
    $filled = [int][math]::Floor(24 * $Done / $Total)
    Write-Host "`r  $($Mod.PadRight(19))" -NoNewline
    Write-Host ([string][char]0x2588 * $filled) -ForegroundColor DarkYellow -NoNewline
    Write-Host ([string][char]0x2591 * (24 - $filled)) -ForegroundColor DarkGray -NoNewline
    Write-Host (' {0,3:0}%  {1:0} / {2:0} MB ' -f (100 * $Done / $Total), ($Done / 1MB), ($Total / 1MB)) -NoNewline
}

function Save-Download($Url, $File, $Mod, $Size) {
    $response = [Net.WebRequest]::Create($Url).GetResponse()
    try {
        $in = $response.GetResponseStream()
        $out = [IO.File]::Create($File)
        $buffer = New-Object byte[] 1MB
        $done = 0
        $timer = [Diagnostics.Stopwatch]::StartNew()
        Write-Bar $Mod 0 $Size
        while (($read = $in.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $out.Write($buffer, 0, $read)
            $done += $read
            if ($timer.ElapsedMilliseconds -ge 100) { Write-Bar $Mod $done $Size; $timer.Restart() }
        }
        Write-Bar $Mod $done $Size
    }
    finally {
        if ($out) { $out.Dispose() }
        $response.Dispose()
    }
}

# Replaces this script with the newest one from GitHub, keeping the settings above. Returns $true if it changed.
function Update-Self {
    $current = [IO.File]::ReadAllText($PSCommandPath) -replace "`r"
    $latest = (Invoke-RestMethod 'https://raw.githubusercontent.com/josh-tf/satisfactory-mods-updater/main/Update-Mods.ps1' -UseBasicParsing) -replace "`r|^\uFEFF"

    # In a -replace replacement, $$ is a plain $.
    $folder = "'$($GameFolder -replace "'", "''")'" -replace '\$', '$$$$'
    $latest = $latest -replace '(?m)^\$GameFolder = .*$', "`$`$GameFolder = $folder"
    foreach ($mod in $Mods.Keys) {
        $value = if ($Mods[$mod]) { 'true' } else { 'false' }
        $latest = $latest -replace "(?m)^(\s*$([regex]::Escape($mod))\s*=\s*)\`$(true|false)", "`${1}`$`$$value"
    }
    if ($latest -ceq $current) { return $false }

    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseInput($latest, [ref]$null, [ref]$errors)
    if ($errors -or $latest -notmatch '(?m)^\$GameFolder = ') { throw 'the download is not a working script' }

    # Windows PowerShell only reads UTF-8 correctly with a byte order mark.
    [IO.File]::WriteAllText("$PSCommandPath.new", ($latest -replace "`n", "`r`n"), (New-Object Text.UTF8Encoding $true))
    Move-Item -LiteralPath "$PSCommandPath.new" -Destination $PSCommandPath -Force
    return $true
}

# The new copy, started from here, sees $selfUpdated and does not check again. A git clone updates with git instead.
if (-not $selfUpdated -and -not (Test-Path -LiteralPath (Join-Path $PSScriptRoot '.git'))) {
    try { $selfUpdated = Update-Self }
    catch { Write-Host "  Could not update this script, carrying on with this copy: $($_.Exception.Message)`n" -ForegroundColor Yellow }
    if ($selfUpdated) {
        Write-Host "  This script was updated. Your settings were kept.`n" -ForegroundColor Green
        & $PSCommandPath
        exit $LASTEXITCODE
    }
}

$factoryGame = "$GameFolder\FactoryGame"
if (-not (Test-Path -LiteralPath $factoryGame)) { Stop-Updater "No FactoryGame folder in '$GameFolder'. Set `$GameFolder at the top of Update-Mods.ps1." }
$factoryGame = Convert-Path -LiteralPath $factoryGame
if (Get-Process -Name 'FactoryGame*' -ErrorAction SilentlyContinue) { Stop-Updater 'Close Satisfactory first: it locks the mod files.' }

$modsFolder = Join-Path $factoryGame 'Mods'
if (-not (Test-Path -LiteralPath (Join-Path $modsFolder 'SML'))) {
    Write-Host "  Satisfactory Mod Loader (SML) is not installed. The mods need it:`n  install it with Satisfactory Mod Manager.`n" -ForegroundColor Yellow
}
New-Item $modsFolder -ItemType Directory -Force | Out-Null

# Work beside the Mods folder, on the same drive, so the finished mod is moved into place and never half-copied.
$work = Join-Path $factoryGame 'ModsUpdaterTemp'
$installedCount = 0
$updatedCount = 0
$failedCount = 0

foreach ($mod in $Mods.Keys) {
    if (-not $Mods[$mod]) { continue }
    try {
        $dest = Join-Path $modsFolder $mod
        if (Test-Path -LiteralPath (Join-Path $dest '.smm')) {
            Write-Mod $mod 'skipped, managed by Satisfactory Mod Manager' Yellow
            continue
        }

        Write-Mod $mod 'checking...' DarkGray -Working
        $installed = $null
        $plugin = Join-Path $dest "$mod.uplugin"
        if (Test-Path -LiteralPath $plugin) { $installed = (Get-Content -LiteralPath $plugin -Raw | ConvertFrom-Json).SemVersion }

        # Repos are named after the mod, apart from these.
        $repo = switch ($mod) { 'TeleportLogistics' { 'teleport-logistics' } 'FactoryVibecoder' { 'factory-vibecoder' } default { $mod.ToLower() } }
        $release = Invoke-RestMethod "https://api.github.com/repos/josh-tf/$repo/releases/latest" -UseBasicParsing
        $latest = $release.tag_name.TrimStart('v')

        if ($installed -eq $latest) { Write-Mod $mod "up to date ($installed)"; continue }
        if ($installed -and [version]($installed -replace '[-+].*') -gt [version]$latest) {
            Write-Mod $mod "yours ($installed) is newer than GitHub ($latest)" Cyan
            continue
        }

        $asset = $release.assets | Where-Object { $_.name -eq "$mod-$latest-Windows.zip" }
        if (-not $asset) { throw "release $latest has no Windows download" }

        if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
        New-Item $work -ItemType Directory | Out-Null
        $zip = Join-Path $work 'mod.zip'
        Save-Download $asset.browser_download_url $zip $mod $asset.size
        if ("sha256:$((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)" -ne $asset.digest) { throw 'the download does not match its checksum on GitHub' }

        Write-Mod $mod 'unpacking...' DarkGray -Working
        $new = Join-Path $work 'new'
        $old = Join-Path $work 'old'
        Expand-Archive -LiteralPath $zip -DestinationPath $new
        if (-not (Test-Path -LiteralPath (Join-Path $new "$mod.uplugin"))) { throw "the download has no $mod.uplugin" }

        if (Test-Path -LiteralPath $dest) { Move-Item -LiteralPath $dest -Destination $old }
        try { Move-Item -LiteralPath $new -Destination $dest }
        catch {
            if (Test-Path -LiteralPath $old) { Move-Item -LiteralPath $old -Destination $dest }
            throw
        }

        if ($installed) { $updatedCount++; Write-Mod $mod "updated $installed to $latest" Green }
        else { $installedCount++; Write-Mod $mod "installed $latest" Green }
    }
    catch {
        $failedCount++
        Write-Mod $mod "failed, $($_.Exception.Message)" Red
        if ($_.Exception.Message -match '403|429|rate limit') { Write-Host '    GitHub allows 60 checks an hour. Try again later.' -ForegroundColor Red }
    }
}

if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }

Write-Host "`n  Done: $updatedCount updated, $installedCount installed." -NoNewline
if ($failedCount) { Write-Host " $failedCount failed." -ForegroundColor Red; exit 1 }
Write-Host ' Have fun!' -ForegroundColor DarkYellow
