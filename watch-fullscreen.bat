@echo off
cd /d "%~dp0"
set /p VID=Type the Twitch VOD number (the folder name) and press Enter: 
cd "%VID%"
"%~dp0mpv.exe" patched.mp4 --external-file=chat.mp4 --fullscreen --lavfi-complex="[vid1][vid2]overlay=W-w:0[vo];[aid1]anull[ao]"
