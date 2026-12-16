#!/bin/bash
# Calls create_ap by oblique, maintained at https://github.com/lakinduakash/linux-wifi-hotspot
set -euo pipefail
cd -- "$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")"
ap=./linux-wifi-hotspot/src/scripts/create_ap
case ${1:-status} in
 status)
    ip -br -4 addr show dev ap0 || { echo '未发现 ap0'; exit 1; }
    iw dev ap0 info
    bash ./01-IP.sh local
    exit ;;
 start|stop) ;;
 *) echo '用法：bash hotspot.sh start 网卡名 | status | stop' >&2; exit 2 ;;
esac
[[ -f $ap ]] || { echo '请先按 README 下载 linux-wifi-hotspot。' >&2; exit 1; }
if [[ $1 == stop ]]; then
    ip link show ap0 >/dev/null 2>&1 || { echo 'ap0 未运行'; exit; }
    ip -o -4 addr show dev ap0 | grep -qF 'inet 192.168.78.1/24 ' || { echo 'ap0 地址不匹配，未操作'; exit 1; }
    exec sudo bash "$ap" --stop ap0
fi
iface=${2:?请用 iw dev 查看电脑无线接口名}
[[ $iface =~ ^[a-zA-Z0-9_.-]+$ && $iface != -* ]] || exit 2
[[ ! -e /sys/class/net/ap0 ]] || { echo 'ap0 已存在，请先查看 status'; exit 1; }
channel=$(iw dev "$iface" info | awk '$1=="channel" {print $2; exit}')
case "$channel" in
    [1-9]|1[0-3]) ;;
    *) channel=6 ;;
esac
echo "2.4 GHz 信道 $channel，保留终端，Ctrl+C 停止。"
read -rp '热点名称 [OPi-Lab]：' ssid
ssid=${ssid:-OPi-Lab}
read -rsp '热点密码：' key; echo
read -rsp '重复密码：' again; echo
if [[ ! $ssid =~ ^[a-zA-Z0-9_-]{1,32}$ || ! $key =~ ^[a-zA-Z0-9_-]{8,63}$ || $key != "$again" ]]; then
    echo '请核对名称和密码格式及两次输入。' >&2; exit 1
fi
unset again
mac=$(python3 -c 'import secrets; print("02:"+secrets.token_bytes(5).hex(":"))')
sudo -v
printf '%s\n%s\n' "$ssid" "$key" | sudo -n env LC_ALL=C bash "$ap" -n --no-dns --no-haveged \
    --mac "$mac" -g 192.168.78.1 --freq-band 2.4 -c "$channel" "$iface"
