@echo off
rem Pixelcade for ES-DE: installed by Pixelcade Companion (Front End Setup). Reinstalling overwrites this file.
rem This asks Pixelcade (pixelweb) to react to the ES-DE "screensaver-start" event and returns at once so ES-DE never waits.
start "" /b curl.exe -s -m 10 -G "http://127.0.0.1:8080/esde/screensaver-start" --data-urlencode "mode=%~1" >nul 2>&1
exit /b 0
