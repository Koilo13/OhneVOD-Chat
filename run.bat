@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0TwitchDownloaderCLI.exe" (
  echo Setup has not been run yet. Double-click setup.bat first.
  pause
  exit /b
)
echo.
echo ===== Twitch VOD + YouTube sound + chat =====
echo.
set /p TW=Paste the Twitch VOD link and press Enter: 
set /p YT=Paste the YouTube VOD link and press Enter: 
for /f %%t in ('powershell -NoProfile -Command "(Get-Date).Ticks"') do set START=%%t

for %%a in ("%TW:/=" "%") do set "VID=%%~a"
for /f "delims=?" %%a in ("%VID%") do set "VID=%%a"
if not exist "%VID%" mkdir "%VID%"
cd "%VID%"

echo.
echo [1/5] Downloading the Twitch VOD (this can take a while)...
if not exist twitch.mp4 yt-dlp -o twitch.mp4 "%TW%"
if not exist twitch.mp4 goto fail

echo [2/5] Downloading the YouTube VOD (low quality, only the sound matters)...
set YTCOOK=
if exist "%~dp0cookies.txt" set YTCOOK=--cookies "%~dp0cookies.txt"
if not exist youtube.mkv yt-dlp %YTCOOK% -f "bv*[height<=360]+ba" --merge-output-format mkv -o youtube.mkv "%YT%"
if exist youtube.mkv goto ytok
if defined YTCOOK goto ytok
echo.
echo YouTube needs a login for this video (age restricted). Trying with your Firefox login...
yt-dlp --cookies-from-browser firefox -f "bv*[height<=360]+ba" --merge-output-format mkv -o youtube.mkv "%YT%"
:ytok
if not exist youtube.mkv goto fail

echo [3/5] Downloading Twitch chat...
if not exist chat.json "%~dp0TwitchDownloaderCLI.exe" chatdownload --id %VID% -o chat.json
if not exist chat.json goto fail

echo [4/5] Turning chat into a video (slow for long streams)...
for /f %%h in ('ffprobe -v error -select_streams v:0 -show_entries stream^=height -of csv^=p^=0 twitch.mp4') do set H=%%h
if not exist chat.mp4 "%~dp0TwitchDownloaderCLI.exe" chatrender -i chat.json -h %H% -w 400 --framerate 30 -o chat.mp4
if not exist chat.mp4 goto fail

echo [5/5] Fixing the muted parts...
if not exist patched.mp4 py "%~dp0vod_patch.py" twitch.mp4 youtube.mkv -o patched.mp4
if not exist patched.mp4 goto fail

echo.
echo All done! Use watch.bat and type %VID% to watch it.
powershell -NoProfile -Command "$d=[TimeSpan]::FromTicks((Get-Date).Ticks - %START%).ToString('h\h\ mm\m'); Write-Host ('Total time: ' + $d); ('Total time: ' + $d) | Out-File time.txt; [System.Media.SystemSounds]::Exclamation.Play(); Add-Type -AssemblyName PresentationFramework; [void][System.Windows.MessageBox]::Show('VOD %VID% is ready (took ' + $d + '). Open watch.bat and type %VID% to watch it.','VOD ready')"
goto end

:fail
echo.
echo Something went wrong - see the messages above. Run this again and it continues where it stopped.
powershell -NoProfile -Command "[System.Media.SystemSounds]::Hand.Play(); Add-Type -AssemblyName PresentationFramework; [void][System.Windows.MessageBox]::Show('Something went wrong with VOD %VID%. Check the black window for details.','VOD failed')"

:end
pause
