#!/bin/bash
# Pixelcade for ES-DE (Linux): the ES-DE "screensaver-start" event.
# Installed by setup-esde.sh. It asks Pixelcade (pixelweb) to react and returns at once so ES-DE never waits.
# $1 = timer/manual (start) or cancel/game-jump/game-start (end)
curl -s -m 10 -G "http://127.0.0.1:8080/esde/screensaver-start" --data-urlencode "mode=$1" >/dev/null 2>&1 &
exit 0
