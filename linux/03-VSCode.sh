#!/bin/bash
set -eu
command -v code >/dev/null || { echo '请安装 VS Code 并检查 code 命令。' >&2; exit 1; }
exec code --new-window --folder-uri 'vscode-remote://ssh-remote+opi/home/orangepi'
