#!/bin/bash
# Pixelcade for ES-DE (Linux): the ES-DE "startup" event.
# Installed by setup-esde.sh. It asks Pixelcade (pixelweb) to react and returns at once so ES-DE never waits.
curl -s -m 10 -G "http://127.0.0.1:8080/esde/startup" >/dev/null 2>&1 &
exit 0
