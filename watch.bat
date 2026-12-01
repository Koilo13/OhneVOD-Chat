@echo off
cd /d "%~dp0"
set /p VID=Type the Twitch VOD number (the folder name) and press Enter: 
cd "%VID%"
"%~dp0mpv.exe" patched.mp4 --external-file=chat.mp4 --lavfi-complex="[vid1][vid2]hstack[vo];[aid1]anull[ao]"
