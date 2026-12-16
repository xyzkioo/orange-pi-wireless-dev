#!/bin/bash
set -eu
ssh -t -o StrictHostKeyChecking=yes opi 'sh ~/.local/opt/opi-vnc/start.sh setup'
set -o pipefail
cd -- "$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")"
ssh -T -o StrictHostKeyChecking=yes -o ExitOnForwardFailure=yes \
    -L 127.0.0.1:15905:127.0.0.1:5905 opi 'sh ~/.local/opt/opi-vnc/start.sh' |
while IFS= read -r line; do
    echo "$line"
    if [[ $line == PORT=5905 ]]; then
        if command -v xtigervncviewer >/dev/null; then
            xtigervncviewer 127.0.0.1::15905 </dev/null &
        elif [[ -x .viewer/usr/bin/xtigervncviewer ]]; then
            LD_LIBRARY_PATH="$PWD/.viewer/usr/lib/x86_64-linux-gnu" .viewer/usr/bin/xtigervncviewer 127.0.0.1::15905 </dev/null &
        else
            echo '请在 VNC 查看器打开 127.0.0.1::15905'
        fi
    fi
done
