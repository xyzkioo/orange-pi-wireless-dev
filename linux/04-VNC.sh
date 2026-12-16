#!/bin/bash
set -eu
ssh -t -o StrictHostKeyChecking=yes opi 'sh ~/.local/opt/opi-vnc/start.sh setup'
echo '看到 PORT=5905 后，在另一个终端运行 xtigervncviewer 127.0.0.1::15905'
exec ssh -T -o StrictHostKeyChecking=yes -o ExitOnForwardFailure=yes \
    -L 127.0.0.1:15905:127.0.0.1:5905 opi 'sh ~/.local/opt/opi-vnc/start.sh'
