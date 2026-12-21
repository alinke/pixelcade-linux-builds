#!/bin/bash
# Pixelcade for ES-DE (Linux): the ES-DE "system-select" event.
# Installed by setup-esde.sh. It asks Pixelcade (pixelweb) to react and returns at once so ES-DE never waits.
# $1 = system name, $2 = system full name
curl -s -m 10 -G "http://127.0.0.1:8080/esde/system-select" --data-urlencode "system=$1" --data-urlencode "fullname=$2" >/dev/null 2>&1 &
exit 0
