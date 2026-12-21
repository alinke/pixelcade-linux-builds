@echo off
rem Pixelcade for ES-DE: installed by Pixelcade Companion (Front End Setup). Reinstalling overwrites this file.
rem This asks Pixelcade (pixelweb) to react to the ES-DE "system-select" event and returns at once so ES-DE never waits.
start "" /b curl.exe -s -m 10 -G "http://127.0.0.1:8080/esde/system-select" --data-urlencode "system=%~1" --data-urlencode "fullname=%~2" >nul 2>&1
exit /b 0
