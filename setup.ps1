# One-time setup for OhneVOD-Chat
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = $PSScriptRoot
Set-Location $dir

function Step($t) { Write-Host ""; Write-Host "== $t ==" -ForegroundColor Cyan }
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

try {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "winget is missing. Install 'App Installer' from the Microsoft Store, then run setup.bat again."
    }

    Step "Installing Python, FFmpeg, yt-dlp, Deno and 7-Zip (accept any pop-ups)"
    foreach ($id in 'Python.Python.3.12', 'Gyan.FFmpeg', 'yt-dlp.yt-dlp', 'DenoLand.Deno', '7zip.7zip') {
        Write-Host "  $id ..."
        winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
    }
    Refresh-Path

    Step "Installing numpy"
    $py = Get-Command py -ErrorAction SilentlyContinue
    if ($py) { & py -m pip install --upgrade numpy }
    else {
        $python = Get-ChildItem "$env:LOCALAPPDATA\Programs\Python", "$env:ProgramFiles" -Filter python.exe -Recurse -ErrorAction SilentlyContinue |
                  Where-Object { $_.FullName -match 'Python3' } | Select-Object -First 1
        if (-not $python) { throw "Python was installed but could not be found. Restart the PC and run setup.bat again." }
        & $python.FullName -m pip install --upgrade numpy
    }

    Step "Downloading TwitchDownloader (chat tool)"
    $rel = Invoke-RestMethod 'https://api.github.com/repos/lay295/TwitchDownloader/releases/latest' -UseBasicParsing
    $asset = $rel.assets | Where-Object { $_.name -match '^TwitchDownloaderCLI-.*-Windows-x64\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw "Could not find the TwitchDownloader download." }
    $zip = Join-Path $env:TEMP 'tdcli.zip'
    Invoke-WebRequest $asset.browser_download_url -OutFile $zip -UseBasicParsing
    $tmp = Join-Path $env:TEMP 'tdcli'
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Expand-Archive $zip -DestinationPath $tmp -Force
    Copy-Item (Get-ChildItem $tmp -Filter TwitchDownloaderCLI.exe -Recurse | Select-Object -First 1).FullName $dir -Force

    Step "Downloading mpv (video player)"
    $rel = Invoke-RestMethod 'https://api.github.com/repos/shinchiro/mpv-winbuild-cmake/releases/latest' -UseBasicParsing
    $asset = $rel.assets | Where-Object { $_.name -match '^mpv-x86_64-\d{8}-git-[0-9a-f]+\.7z$' } | Select-Object -First 1
    if (-not $asset) { throw "Could not find the mpv download." }
    $7zfile = Join-Path $env:TEMP 'mpv.7z'
    Invoke-WebRequest $asset.browser_download_url -OutFile $7zfile -UseBasicParsing
    $7z = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($7z) { & $7z e $7zfile mpv.exe "-o$dir" -y | Out-Null }
    else { tar -xf $7zfile -C $dir mpv.exe }
    if (-not (Test-Path (Join-Path $dir 'mpv.exe'))) { throw "Could not unpack mpv." }

    Step "Checking"
    $ok = $true
    foreach ($c in 'ffmpeg', 'ffprobe', 'yt-dlp') {
        if (Get-Command $c -ErrorAction SilentlyContinue) { Write-Host "  OK  $c" }
        else { Write-Host "  ??  $c not found yet (may need a PC restart)" -ForegroundColor Yellow; $ok = $false }
    }
    foreach ($f in 'TwitchDownloaderCLI.exe', 'mpv.exe') { Write-Host "  OK  $f" }

    Write-Host ""
    if ($ok) { Write-Host "Setup finished! Close this window and double-click run.bat." -ForegroundColor Green }
    else { Write-Host "Almost done - restart your PC, then use run.bat." -ForegroundColor Yellow }
}
catch {
    Write-Host ""
    Write-Host "Setup failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "You can run setup.bat again - it skips what is already installed."
}
