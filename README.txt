OhneVOD-Chat
============
Watch a full Twitch VOD with Twitch chat on the side - and with the sound
that Twitch muted brought back from the YouTube upload.

 - Video + chat come from Twitch, so nothing is cut and chat is always in sync.
 - Muted parts get their sound from the YouTube VOD. Cuts in the YouTube
   version are found automatically.
 - Parts that are muted on Twitch AND cut from YouTube stay silent
   (there is no sound for them anywhere).

Windows 10/11 only. Needs some free disk space (a few GB per stream).


FIRST TIME
----------
1. Unzip this folder somewhere easy, e.g. C:\OhneVOD-Chat
2. Double-click setup.bat and wait. It installs Python, FFmpeg, yt-dlp,
   7-Zip, the TwitchDownloader chat tool and the mpv player.
   (If Windows warns you: "More info" -> "Run anyway".)


EVERY STREAM
------------
1. Double-click run.bat
2. Paste the Twitch VOD link, press Enter.
   Paste the YouTube VOD link of the same stream, press Enter.
3. Walk away. You get a sound + pop-up when it's ready
   (a long stream can take an hour or more).
4. Double-click watch.bat and type the VOD number (the folder name).
   - watch.bat             = chat next to the video
   - watch-fullscreen.bat  = chat on top of the right edge, fills the screen

If something fails, just run run.bat again with the same links -
it continues where it stopped. Delete a stream's folder when you're done.

Player keys: F = fullscreen, Space = pause, arrows = skip.

AGE-RESTRICTED YOUTUBE VODS
---------------------------
Some YouTube VODs need you to be logged in. run.bat then tries your
Firefox login automatically: install Firefox, log in to YouTube there
(an adult account), close Firefox, and run run.bat again.
(Chrome/Edge logins can't be read by the downloader on Windows.)


PLEASE
------
This is for watching on your own PC. Don't re-upload the results -
the muted parts are copyrighted music, and the VODs are the streamer's content.
