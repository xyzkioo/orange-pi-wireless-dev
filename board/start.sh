#!/bin/sh
# Use a system package or the local x11vnc bundle already on the board.
set -eu
umask 077
cd "$HOME/.local/opt/opi-vnc"
server=x11vnc
if [ -x ./usr/bin/x11vnc ]; then
    export LD_LIBRARY_PATH="$PWD/usr/lib/aarch64-linux-gnu"
    server=./usr/bin/x11vnc
fi
if ! command -v "$server" >/dev/null; then
    echo "Install x11vnc on the board first." >&2
    exit 1
fi
if [ "${1:-}" = setup ]; then
    if [ ! -s passwd ]; then
        echo "Choose a separate 8-character VNC password."
        "$server" -storepasswd "$PWD/passwd"
    fi
    test -s passwd
    exit
fi
test -s passwd
exec "$server" -display :0 -auth "$HOME/.Xauthority" -localhost -no6 -rfbport 5905 -rfbauth "$PWD/passwd" -once -timeout 90 -noxdamage -quiet
