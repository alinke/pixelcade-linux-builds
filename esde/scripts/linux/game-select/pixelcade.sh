#!/bin/bash
# Pixelcade for ES-DE (Linux): the ES-DE "game-select" event.
# Installed by setup-esde.sh. It asks Pixelcade (pixelweb) to react and returns at once so ES-DE never waits.
# $1 = ROM path, $2 = game name, $3 = system name, $4 = system full name
curl -s -m 10 -G "http://127.0.0.1:8080/esde/game-select" --data-urlencode "rom=$1" --data-urlencode "game=$2" --data-urlencode "system=$3" --data-urlencode "fullname=$4" >/dev/null 2>&1 &
exit 0
