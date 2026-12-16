#!/bin/bash
set -eu
cd "$(dirname "$(realpath "$0")")/.."
bin=$(mktemp)
trap 'unlink "$bin"' EXIT
gcc -O2 -Wall -Wextra -Werror -no-pie -s src/launcher.c -o "$bin"
for name in 01-查询IP 02-SSH登录 03-VSCode 04-VNC桌面 05-开启热点 06-关闭热点 07-热点状态; do
    install -m755 "$bin" "$name"
done
