@echo off
rem Pixelcade for ES-DE: installed by Pixelcade Companion (Front End Setup). Reinstalling overwrites this file.
rem This asks Pixelcade (pixelweb) to react to the ES-DE "game-select" event and returns at once so ES-DE never waits.
start "" /b curl.exe -s -m 10 -G "http://127.0.0.1:8080/esde/game-select" --data-urlencode "rom=%~1" --data-urlencode "game=%~2" --data-urlencode "system=%~3" --data-urlencode "fullname=%~4" >nul 2>&1
exit /b 0
